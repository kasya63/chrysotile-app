import 'dart:convert';
import 'dart:io';

import 'package:chrysotile_app/core/models/post_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';

/// Image cache shared by every network picture in the app. Long-lived so
/// photos of saved articles stay available offline.
class AppImageCache {
  static const key = 'chrysotileImages';

  static final CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod: const Duration(days: 60),
      maxNrOfCacheObjects: 1500,
    ),
  );
}

/// Article texts and the last loaded feeds, kept on disk for reading
/// without internet. Lives in Application Support — «Очистить кэш» and the
/// system do not remove it.
class OfflineStore {
  OfflineStore({Future<Directory> Function()? baseDir})
      : _baseDir = baseDir ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _baseDir;

  /// How many recently opened articles are kept besides bookmarks.
  static const recentLimit = 30;

  Directory? _dir;

  Future<Directory> _root() async {
    if (_dir != null) {
      return _dir!;
    }
    final base = await _baseDir();
    final dir = Directory('${base.path}/offline');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return _dir = dir;
  }

  Future<File> _file(String name) async => File('${(await _root()).path}/$name');

  Future<void> _writeJson(String name, Object data) async {
    final file = await _file(name);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(data), flush: true);
    await tmp.rename(file.path);
  }

  Future<Object?> _readJson(String name) async {
    try {
      final file = await _file(name);
      if (!await file.exists()) {
        return null;
      }
      return jsonDecode(await file.readAsString());
    } catch (error) {
      debugPrint('Offline read $name failed: $error');
      return null;
    }
  }

  // ---- feeds -------------------------------------------------------------

  Future<void> saveFeed(String key, Map<String, dynamic> json) =>
      _writeJson('feed_${_safe(key)}.json', json);

  Future<Map<String, dynamic>?> loadFeed(String key) async {
    final data = await _readJson('feed_${_safe(key)}.json');
    return data is Map<String, dynamic> ? data : null;
  }

  // ---- articles ----------------------------------------------------------

  Future<void> saveArticle(PostCard post, {bool recent = true}) async {
    if (post.id <= 0 || post.contentHtml == null) {
      return;
    }
    await _writeJson('post_${post.id}.json', post.toJson());
    if (recent) {
      await _touchRecent(post.id);
    }
  }

  Future<PostCard?> loadArticle(int id) async {
    final data = await _readJson('post_$id.json');
    return data is Map<String, dynamic> ? PostCard.fromJson(data) : null;
  }

  Future<bool> hasArticle(int id) async => (await _file('post_$id.json')).exists();

  /// Keeps the [recentLimit] latest opened articles plus every id in
  /// [keep] (bookmarks); older ones are deleted.
  Future<void> prune(Set<int> keep) async {
    final recent = await _recentIds();
    final allowed = {...recent.take(recentLimit), ...keep};
    final root = await _root();
    await for (final entity in root.list()) {
      final name = entity.uri.pathSegments.last;
      final match = RegExp(r'^post_(\d+)\.json$').firstMatch(name);
      if (match != null && !allowed.contains(int.parse(match.group(1)!))) {
        try {
          await entity.delete();
        } catch (_) {}
      }
    }
  }

  Future<List<int>> _recentIds() async {
    final data = await _readJson('recent.json');
    return data is List ? data.whereType<int>().toList() : <int>[];
  }

  Future<void> _touchRecent(int id) async {
    final ids = await _recentIds();
    ids
      ..remove(id)
      ..insert(0, id);
    await _writeJson('recent.json', ids.take(recentLimit * 2).toList());
  }

  /// Downloads the hero photo and the pictures inside the text so the
  /// article opens with images offline.
  Future<void> prefetchImages(PostCard post) async {
    final urls = <String>{
      if (post.image.hasUrl) post.image.url,
      if (post.thumbnail.hasUrl) post.thumbnail.url,
      ...imageUrlsInHtml(post.contentHtml ?? ''),
    };
    for (final url in urls) {
      try {
        await AppImageCache.instance.downloadFile(url);
      } catch (_) {
        // Missing or broken picture — the text is still saved.
      }
    }
  }

  static String _safe(String key) =>
      key.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
}

/// `src` / `data-src` of `<img>` tags, made absolute for chrysotile.kz.
List<String> imageUrlsInHtml(String html) {
  final re = RegExp(
    r'''<img[^>]+?(?:data-src|src)\s*=\s*["']([^"']+)["']''',
    caseSensitive: false,
  );
  final result = <String>[];
  for (final m in re.allMatches(html)) {
    var src = m.group(1)!.trim();
    if (src.isEmpty || src.startsWith('data:')) {
      continue;
    }
    if (src.startsWith('//')) {
      src = 'https:$src';
    } else if (src.startsWith('/')) {
      src = 'https://chrysotile.kz$src';
    }
    result.add(src);
  }
  return result;
}
