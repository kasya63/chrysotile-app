import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:chrysotile_app/core/models/post_models.dart';
import 'package:chrysotile_app/features/bookmarks/bookmark_save.dart';
import 'package:chrysotile_app/features/feed/article_screen.dart';
import 'package:chrysotile_app/features/feed/feed_providers.dart';
import 'package:chrysotile_app/shared/widgets/error_state.dart';
import 'package:chrysotile_app/shared/widgets/post_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chrysotile_app/shared/widgets/readable_width.dart';

class CategoryFeedScreen extends ConsumerStatefulWidget {
  const CategoryFeedScreen({
    super.key,
    required this.slug,
    required this.title,
  });

  final String slug;
  final String title;

  @override
  ConsumerState<CategoryFeedScreen> createState() => _CategoryFeedScreenState();
}

class _CategoryFeedScreenState extends ConsumerState<CategoryFeedScreen> {
  final _scrollController = ScrollController();
  PaginatedPosts? _feed;
  Object? _error;
  bool _loading = true;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _load(page: 1);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final feed = _feed;
    if (feed != null &&
        feed.hasMore &&
        !_loadingMore &&
        position.pixels >= position.maxScrollExtent - 320) {
      _load(page: feed.page + 1);
    }
  }

  Future<void> _load({required int page}) async {
    setState(() {
      if (page == 1) {
        _loading = true;
      } else {
        _loadingMore = true;
      }
      _error = null;
    });

    try {
      final pageResult = await ref.read(apiProvider).fetchFeed(
            category: widget.slug,
            page: page,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _feed = page == 1 ? pageResult : (_feed?.merge(pageResult) ?? pageResult);
        _loading = false;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error;
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _feed == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _feed == null) {
      return ErrorState(
        message: _error.toString(),
        onRetry: () => _load(page: 1),
      );
    }

    final feed = _feed;
    if (feed == null || feed.items.isEmpty) {
      return Center(child: Text(context.l10n.categoryEmpty));
    }

    Widget card(PostCard post) => NewsListCard(
          post: post,
          bookmarked: ref.watch(isBookmarkedProvider(post.id)),
          onTap: () => openArticle(context, post.id),
          onBookmarkTap: () {
            handleBookmarkTap(
              context: context,
              ref: ref,
              post: post,
            );
          },
        );

    // Tablets: two cards per row.
    final perRow = isTwoColumn(context) ? 2 : 1;
    final rows = (feed.items.length + perRow - 1) ~/ perRow;
    final more = feed.hasMore || _loadingMore ? 1 : 0;

    return RefreshIndicator(
      onRefresh: () => _load(page: 1),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: rows + more,
        itemBuilder: (context, index) {
          if (index >= rows) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (perRow == 1) {
            return card(feed.items[index]);
          }
          final first = index * 2;
          return TwoColumnRow(
            left: card(feed.items[first]),
            right: first + 1 < feed.items.length
                ? card(feed.items[first + 1])
                : null,
          );
        },
      ),
    );
  }
}
