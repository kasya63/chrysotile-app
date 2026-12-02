import 'package:chrysotile_app/core/config/app_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where a clip plays from — the two options compared in the test build.
enum VideoSource {
  /// A: Shorts of the newspaper's YouTube channel, YouTube player.
  youtube,

  /// B: our own MP4 files, native player.
  files,
}

class VideoClip {
  const VideoClip({
    required this.title,
    required this.date,
    this.youtubeId,
    this.fileUrl,
    this.posterUrl,
    this.shareUrl,
    this.instagramUrl,
    this.articleId,
  });

  final String title;
  final String date;
  final String? youtubeId;
  final String? fileUrl;
  final String? posterUrl;
  final String? shareUrl;
  final String? instagramUrl;
  final int? articleId;
}

final _dio = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ),
);

/// Variant A. The channel's public RSS feed: no API key, no quota.
/// In the real build the server would cache this list.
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

/// Variant B. A JSON list of our own files:
/// `[{"url": "...mp4", "title": "...", "poster": "...", "date": "...",
///   "instagram": "...", "article_id": 123}]`.
Future<List<VideoClip>> fetchFiles() async {
  if (AppConfig.videoFilesListUrl.isEmpty) {
    return const [];
  }
  final response = await _dio.get<List<dynamic>>(AppConfig.videoFilesListUrl);
  return [
    for (final item in response.data ?? const [])
      if (item is Map && (item['url'] as String? ?? '').isNotEmpty)
        VideoClip(
          title: item['title'] as String? ?? '',
          date: item['date'] as String? ?? '',
          fileUrl: item['url'] as String,
          posterUrl: item['poster'] as String?,
          shareUrl: item['share'] as String? ?? item['instagram'] as String?,
          instagramUrl: item['instagram'] as String?,
          articleId: item['article_id'] as int?,
        ),
  ];
}

final videoSourceProvider = StateProvider<VideoSource>(
  (ref) => VideoSource.youtube,
);

final videoClipsProvider = FutureProvider.family<List<VideoClip>, VideoSource>(
  (ref, source) => source == VideoSource.youtube ? fetchShorts() : fetchFiles(),
);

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
