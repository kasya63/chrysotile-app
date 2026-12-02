import 'package:chrysotile_app/core/models/auth_models.dart';
import 'package:chrysotile_app/core/models/post_models.dart';
import 'package:chrysotile_app/core/storage/bookmarks_store.dart';
import 'package:chrysotile_app/core/storage/offline_store.dart';
import 'package:chrysotile_app/features/auth/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

export 'package:chrysotile_app/features/auth/auth_providers.dart'
    show apiProvider;

final offlineStoreProvider = Provider<OfflineStore>((ref) => OfflineStore());

/// True while the app shows saved content because the network failed.
final offlineModeProvider = StateProvider<bool>((ref) => false);

final homeFeedProvider = FutureProvider<HomeFeed>((ref) async {
  final api = ref.watch(apiProvider);
  final store = ref.watch(offlineStoreProvider);
  try {
    final json = await api.fetchHomeJson();
    ref.read(offlineModeProvider.notifier).state = false;
    await store.saveFeed('home', json);
    // Fresh news — let the home-screen widgets reload too.
    HomeWidget.updateWidget(
      iOSName: 'NewsWidget',
      qualifiedAndroidName: 'kz.chrysotile.chrysotile_app.NewsWidgetProvider',
    ).catchError((_) => false);
    return HomeFeed.fromJson(json);
  } catch (error) {
    final cached = await store.loadFeed('home');
    if (cached == null) {
      rethrow;
    }
    ref.read(offlineModeProvider.notifier).state = true;
    return HomeFeed.fromJson(cached);
  }
});

/// Full article: from the network (and then saved), or from the offline
/// copy when there is no connection.
final postProvider = FutureProvider.family<PostCard, int>((ref, id) async {
  final api = ref.watch(apiProvider);
  final store = ref.watch(offlineStoreProvider);
  try {
    final post = await api.fetchPost(id);
    await store.saveArticle(post);
    return post;
  } catch (error) {
    final saved = await store.loadArticle(id);
    if (saved == null) {
      rethrow;
    }
    return saved;
  }
});

final categoriesProvider = FutureProvider<List<CategoryInfo>>((ref) async {
  final api = ref.watch(apiProvider);
  return api.fetchCategories();
});

final commentsProvider =
    FutureProvider.family<List<ArticleComment>, int>((ref, postId) async {
  final api = ref.watch(apiProvider);
  return api.fetchComments(postId);
});

/// Selected category slug on home; null = all latest news.
final homeCategoryFilterProvider = StateProvider<String?>((ref) => null);

class HomeLatestFeedState {
  const HomeLatestFeedState({
    this.items = const [],
    this.page = 0,
    this.total = 0,
    this.loading = false,
    this.loadingMore = false,
    this.error,
    this.category,
  });

  final List<PostCard> items;
  final int page;
  final int total;
  final bool loading;
  final bool loadingMore;
  final Object? error;
  final String? category;

  bool get hasMore => items.length < total;

  HomeLatestFeedState copyWith({
    List<PostCard>? items,
    int? page,
    int? total,
    bool? loading,
    bool? loadingMore,
    Object? error,
    bool clearError = false,
    String? category,
    bool clearCategory = false,
  }) {
    return HomeLatestFeedState(
      items: items ?? this.items,
      page: page ?? this.page,
      total: total ?? this.total,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      error: clearError ? null : (error ?? this.error),
      category: clearCategory ? null : (category ?? this.category),
    );
  }
}

class HomeLatestFeedNotifier extends StateNotifier<HomeLatestFeedState> {
  HomeLatestFeedNotifier(this._ref) : super(const HomeLatestFeedState()) {
    refresh();
  }

  final Ref _ref;

  Future<void> refresh() async {
    final category = _ref.read(homeCategoryFilterProvider);
    state = HomeLatestFeedState(loading: true, category: category);
    try {
      final api = _ref.read(apiProvider);
      final store = _ref.read(offlineStoreProvider);
      final cacheKey = 'latest_${category ?? 'all'}';
      PaginatedPosts page;
      try {
        final json = await api.fetchFeedJson(category: category, page: 1);
        await store.saveFeed(cacheKey, json);
        page = PaginatedPosts.fromJson(json);
      } catch (error) {
        final cached = await store.loadFeed(cacheKey);
        if (cached == null) {
          rethrow;
        }
        page = PaginatedPosts.fromJson(cached);
        // Offline: show what we have, without «load more».
        page = PaginatedPosts(
          items: page.items,
          total: page.items.length,
          page: 1,
          perPage: page.perPage,
        );
      }
      if (!mounted) return;
      state = HomeLatestFeedState(
        items: page.items,
        page: page.page,
        total: page.total,
        category: category,
      );
    } catch (error) {
      if (!mounted) return;
      state = HomeLatestFeedState(error: error, category: category);
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) {
      return;
    }
    state = state.copyWith(loadingMore: true, clearError: true);
    try {
      final api = _ref.read(apiProvider);
      final next = await api.fetchFeed(
        category: state.category,
        page: state.page + 1,
      );
      if (!mounted) return;
      state = state.copyWith(
        items: [...state.items, ...next.items],
        page: next.page,
        total: next.total,
        loadingMore: false,
      );
    } catch (error) {
      if (!mounted) return;
      state = state.copyWith(loadingMore: false, error: error);
    }
  }
}

final homeLatestFeedProvider =
    StateNotifierProvider<HomeLatestFeedNotifier, HomeLatestFeedState>((ref) {
  final notifier = HomeLatestFeedNotifier(ref);
  ref.listen<String?>(homeCategoryFilterProvider, (previous, next) {
    if (previous != next) {
      notifier.refresh();
    }
  });
  return notifier;
});

final bookmarksStoreProvider = Provider<BookmarksStore>((ref) {
  return BookmarksStore();
});

class BookmarksNotifier extends StateNotifier<AsyncValue<BookmarksData>> {
  BookmarksNotifier(this._store) : super(const AsyncValue.loading()) {
    _load();
  }

  final BookmarksStore _store;

  Future<void> _load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_store.load);
  }

  Future<void> _persist(BookmarksData data) async {
    state = AsyncValue.data(data);
    await _store.save(data);
  }

  Future<void> toggle(PostCard post, {String? folderId}) async {
    final current = state.value ?? const BookmarksData();
    final items = List<BookmarkItem>.of(current.items);
    final index = items.indexWhere((item) => item.post.id == post.id);
    if (index >= 0) {
      items.removeAt(index);
    } else {
      items.insert(
        0,
        BookmarkItem(
          post: post,
          folderId: folderId,
          savedAt: DateTime.now().toIso8601String(),
        ),
      );
    }
    await _persist(current.copyWith(items: items));
  }

  Future<void> moveToFolder(int postId, String? folderId) async {
    final current = state.value ?? const BookmarksData();
    final items = current.items
        .map(
          (item) => item.post.id == postId
              ? item.copyWith(
                  folderId: folderId,
                  clearFolder: folderId == null,
                )
              : item,
        )
        .toList();
    await _persist(current.copyWith(items: items));
  }

  Future<void> createFolder(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final current = state.value ?? const BookmarksData();
    final folder = BookmarkFolder(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
    );
    await _persist(
      current.copyWith(folders: [...current.folders, folder]),
    );
  }

  Future<void> renameFolder(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || id == readLaterFolderId) {
      return;
    }
    final current = state.value ?? const BookmarksData();
    final folders = current.folders
        .map((folder) => folder.id == id ? folder.copyWith(name: trimmed) : folder)
        .toList();
    await _persist(current.copyWith(folders: folders));
  }

  Future<void> deleteFolder(String id) async {
    if (id == readLaterFolderId) {
      return;
    }
    final current = state.value ?? const BookmarksData();
    final folders =
        current.folders.where((folder) => folder.id != id).toList();
    final items = current.items
        .map(
          (item) => item.folderId == id
              ? item.copyWith(clearFolder: true)
              : item,
        )
        .toList();
    await _persist(current.copyWith(folders: folders, items: items));
  }

  bool contains(int id) {
    return state.value?.items.any((item) => item.post.id == id) ?? false;
  }
}

final bookmarksProvider =
    StateNotifierProvider<BookmarksNotifier, AsyncValue<BookmarksData>>((ref) {
  return BookmarksNotifier(ref.watch(bookmarksStoreProvider));
});

final isBookmarkedProvider = Provider.family<bool, int>((ref, id) {
  final bookmarks = ref.watch(bookmarksProvider);
  return bookmarks.value?.items.any((item) => item.post.id == id) ?? false;
});

/// Keeps every bookmarked article (text + pictures) on the device, and
/// drops saved copies that are neither bookmarked nor recently opened.
class OfflineSync {
  OfflineSync(this._ref) {
    _ref.listen<AsyncValue<BookmarksData>>(
      bookmarksProvider,
      (_, next) {
        final data = next.valueOrNull;
        if (data != null) {
          sync(data);
        }
      },
      fireImmediately: true,
    );
  }

  final Ref _ref;
  bool _running = false;
  bool _again = false;

  Future<void> sync(BookmarksData data, {bool images = true}) async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      final store = _ref.read(offlineStoreProvider);
      final api = _ref.read(apiProvider);
      final ids = data.items.map((i) => i.post.id).toSet();
      for (final id in ids) {
        try {
          var post = await store.loadArticle(id);
          if (post == null) {
            post = await api.fetchPost(id);
            await store.saveArticle(post, recent: false);
          }
          if (images) {
            await store.prefetchImages(post);
          }
        } catch (_) {
          // Offline right now — will retry on the next change or start.
        }
      }
      await store.prune(ids);
    } finally {
      _running = false;
      if (_again) {
        _again = false;
        final latest = _ref.read(bookmarksProvider).valueOrNull;
        if (latest != null) {
          await sync(latest, images: images);
        }
      }
    }
  }

  /// After «Очистить кэш» the pictures of saved articles are downloaded again.
  Future<void> resync() async {
    final data = _ref.read(bookmarksProvider).valueOrNull;
    if (data != null) {
      await sync(data);
    }
  }
}

final offlineSyncProvider = Provider<OfflineSync>((ref) => OfflineSync(ref));
