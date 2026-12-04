import 'package:chrysotile_app/core/config/app_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One vertical clip (YouTube Short) of the newspaper's channel.
class VideoClip {
  const VideoClip({
    required this.title,
    required this.date,
    required this.youtubeId,
    this.posterUrl,
    this.shareUrl,
  });

  final String title;
  final String date;
  final String youtubeId;
  final String? posterUrl;
  final String? shareUrl;
}

final _dio = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

/// The channel's public RSS feed: no API key, no quota.
Future<List<VideoClip>> fetchShorts() async {
  final response = await _dio.get<String>(
    'https://www.youtube.com/feeds/videos.xml',
    queryParameters: {'channel_id': AppConfig.youtubeChannelId},
    options: Options(responseType: ResponseType.plain),
  );
  return parseShortsFeed(response.data ?? '');
}

List<VideoClip> parseShortsFeed(String xml) {
  String tag(String body, String name) {
    final m = RegExp('<$name>(.*?)</$name>', dotAll: true).firstMatch(body);
    return _unescape(m?.group(1)?.trim() ?? '');
  }

  final clips = <VideoClip>[];
  for (final m in RegExp(
    r'<entry>(.*?)</entry>',
    dotAll: true,
  ).allMatches(xml)) {
    final body = m.group(1)!;
    final link =
        RegExp(
          r'<link rel="alternate" href="([^"]+)"',
        ).firstMatch(body)?.group(1) ??
        '';
    if (!link.contains('/shorts/')) {
      continue; // only vertical clips
    }
    final id = tag(body, 'yt:videoId');
    if (id.isEmpty) {
      continue;
    }
    final thumb = RegExp(
      r'<media:thumbnail url="([^"]+)"',
    ).firstMatch(body)?.group(1);
    final published = tag(body, 'published');
    clips.add(
      VideoClip(
        title: tag(body, 'title'),
        date: _date(published),
        youtubeId: id,
        posterUrl: thumb,
        shareUrl: link,
      ),
    );
  }
  return clips;
}

final shortsProvider = FutureProvider<List<VideoClip>>((ref) => fetchShorts());

String _date(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) {
    return '';
  }
  final local = d.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year}';
}

String _unescape(String s) => s
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>');
