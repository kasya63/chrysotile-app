import 'dart:io';

import 'package:chrysotile_app/core/models/post_models.dart';
import 'package:chrysotile_app/core/storage/offline_store.dart';
import 'package:flutter_test/flutter_test.dart';

PostCard _post(int id, {String? html = '<p>Текст</p>'}) => PostCard.fromJson({
      'id': id,
      'title': 'Новость $id',
      'content_html': html,
    });

void main() {
  late Directory tmp;
  late OfflineStore store;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('offline_test');
    store = OfflineStore(baseDir: () async => tmp);
  });

  tearDown(() => tmp.delete(recursive: true));

  test('saved article is read back with its text', () async {
    await store.saveArticle(_post(7));
    final back = await store.loadArticle(7);
    expect(back?.title, 'Новость 7');
    expect(back?.contentHtml, '<p>Текст</p>');
  });

  test('cards without text are not saved', () async {
    await store.saveArticle(_post(8, html: null));
    expect(await store.hasArticle(8), isFalse);
  });

  test('prune keeps bookmarks and recent, drops the rest', () async {
    for (var i = 1; i <= OfflineStore.recentLimit + 5; i++) {
      await store.saveArticle(_post(i));
    }
    await store.saveArticle(_post(999), recent: false); // bookmark
    await store.saveArticle(_post(1000), recent: false); // neither
    await store.prune({999});
    expect(await store.hasArticle(999), isTrue);
    expect(await store.hasArticle(1000), isFalse);
    expect(await store.hasArticle(OfflineStore.recentLimit + 5), isTrue);
    expect(await store.hasArticle(1), isFalse); // oldest recent
  });

  test('feeds round-trip', () async {
    await store.saveFeed('latest_all', {'items': [], 'total': 3});
    expect((await store.loadFeed('latest_all'))?['total'], 3);
    expect(await store.loadFeed('missing'), isNull);
  });

  test('image urls are found in article html', () {
    final urls = imageUrlsInHtml(
      '<img src="/wp-content/a.jpg"><img data-src="//cdn.x/b.png" src="data:,">'
      '<IMG SRC=\'https://chrysotile.kz/c.webp\'>',
    );
    expect(urls, [
      'https://chrysotile.kz/wp-content/a.jpg',
      'https://cdn.x/b.png',
      'https://chrysotile.kz/c.webp',
    ]);
  });
}
