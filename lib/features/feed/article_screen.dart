import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chrysotile_app/core/storage/offline_store.dart';
import 'package:chrysotile_app/core/config/app_config.dart';
import 'package:chrysotile_app/core/storage/text_scale_store.dart';
import 'package:chrysotile_app/core/theme/app_theme.dart';
import 'package:chrysotile_app/core/theme/appearance_provider.dart';
import 'package:chrysotile_app/core/theme/text_scale_provider.dart';
import 'package:chrysotile_app/features/bookmarks/bookmark_save.dart';
import 'package:chrysotile_app/features/feed/comments_section.dart';
import 'package:chrysotile_app/features/feed/feed_providers.dart';
import 'package:chrysotile_app/shared/widgets/error_state.dart';
import 'package:chrysotile_app/shared/widgets/image_viewer.dart';
import 'package:chrysotile_app/shared/widgets/post_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:share_plus/share_plus.dart';
import 'package:chrysotile_app/shared/widgets/readable_width.dart';

void openArticle(BuildContext context, int id) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ArticleScreen(postId: id),
    ),
  );
}

class ArticleScreen extends ConsumerStatefulWidget {
  const ArticleScreen({super.key, required this.postId});

  final int postId;

  @override
  ConsumerState<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends ConsumerState<ArticleScreen> {
  final _commentsKey = GlobalKey();

  void _scrollToComments() {
    final target = _commentsKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Aa opens a choice of text size; «Отмена» keeps the current one.
  Future<void> _pickTextSize() async {
    final current = ref.read(textScaleProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.blueSoft : AppColors.blue;
    final picked = await showModalBottomSheet<double>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(
                context.l10n.textSize,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            for (final entry in TextScaleStore.labels(context.l10n).entries)
              ListTile(
                minTileHeight: 52,
                title: Text(
                  entry.value,
                  style: TextStyle(
                    fontSize: 17 * entry.key,
                    fontWeight:
                        entry.key == current ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
                trailing: entry.key == current
                    ? Icon(Icons.check, color: accent)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(entry.key),
              ),
            const SizedBox(height: 4),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: Text(
                context.l10n.cancel,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null && picked != current) {
      await ref.read(textScaleProvider.notifier).setScale(picked);
    }
  }

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(apiProvider).trackView(widget.postId);
    });
  }

  Future<void> _share(String title, String permalink) async {
    final text = permalink.isNotEmpty ? '$title\n$permalink' : title;
    await SharePlus.instance.share(ShareParams(text: text, subject: title));
  }

  @override
  Widget build(BuildContext context) {
    final post = ref.watch(postProvider(widget.postId));
    final bookmarked = ref.watch(isBookmarkedProvider(widget.postId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(),
      body: ReadableWidth(child: post.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          message: error.toString(),
          onRetry: () => ref.invalidate(postProvider(widget.postId)),
        ),
        data: (article) {
          final related = article.related.take(3).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 48),
            children: [
              if (article.image.hasUrl)
                GestureDetector(
                  onTap: () => openImageViewer(context, article.image.url),
                  // iPad: a near-square photo would take the whole screen;
                  // keep it to half the height, whole and centred.
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: isTwoColumn(context)
                            ? MediaQuery.sizeOf(context).height * 0.5
                            : double.infinity,
                      ),
                      child: PostImageFrame.natural(image: article.image),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (article.categories.isNotEmpty) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.blue.withValues(alpha: 0.25)
                          : AppColors.categoryBadge,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      article.categories.first.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.blueSoft : AppColors.blue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                article.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
              ),
              if (article.subtitle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  article.subtitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 19,
                        color: isDark
                            ? AppColors.darkTextSoft
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                '${article.dateDisplay} · ${context.l10n.readingMinutes(article.readingMin)} · ${context.l10n.viewsCount(article.views)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      color: isDark
                          ? AppColors.darkTextSoft
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 14),
              _ActionBar(
                bookmarked: bookmarked,
                commentCount:
                    ref.watch(commentsProvider(article.id)).valueOrNull?.length,
                onShare: () => _share(article.title, article.permalink),
                onBookmark: () => handleBookmarkTap(
                  context: context,
                  ref: ref,
                  post: article,
                ),
                onTextSize: _pickTextSize,
                onComments: _scrollToComments,
              ),
              const SizedBox(height: 20),
              if ((article.contentHtml ?? '').isNotEmpty)
                HtmlWidget(
                  article.contentHtml!,
                  textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontFamily: ref.watch(appearanceProvider).bodyFont,
                        fontSize: 19,
                        height: 1.6,
                      ),
                  // Photos inside the text open in the zoomable viewer.
                  customWidgetBuilder: (element) {
                    if (element.localName != 'img') {
                      return null;
                    }
                    var src = element.attributes['src'] ?? '';
                    if (src.isEmpty) {
                      src = element.attributes['data-src'] ?? '';
                    }
                    if (src.isEmpty) {
                      return null;
                    }
                    if (src.startsWith('//')) {
                      src = 'https:$src';
                    } else if (src.startsWith('/')) {
                      src = '${AppConfig.siteUrl}$src';
                    }
                    final url = src;
                    return _ZoomableHtmlImage(url: url);
                  },
                ),
              const SizedBox(height: 28),
              KeyedSubtree(
                key: _commentsKey,
                child: CommentsSection(postId: article.id),
              ),
              if (related.isNotEmpty) ...[
                const SizedBox(height: 32),
                Text(
                  context.l10n.readAlso,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                // iPad: the related stories as photo cards in one row.
                if (isTwoColumn(context))
                  NewsPairRow(
                    posts: related,
                    onTap: (item) => openArticle(context, item.id),
                  )
                else
                ...related.map(
                  (item) {
                    final relatedBookmarked =
                        ref.watch(isBookmarkedProvider(item.id));
                    return NewsListCard(
                      post: item,
                      bookmarked: relatedBookmarked,
                      onTap: () => openArticle(context, item.id),
                      onBookmarkTap: () {
                        handleBookmarkTap(
                          context: context,
                          ref: ref,
                          post: item,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 40),
              ],
            ],
          );
        },
      )),
    );
  }
}

class _ZoomableHtmlImage extends StatelessWidget {
  const _ZoomableHtmlImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width - 32;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: GestureDetector(
            onTap: () => openImageViewer(context, url),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: width,
                child: CachedNetworkImage(
    cacheManager: AppImageCache.instance,
                  imageUrl: url,
                  fit: BoxFit.fitWidth,
                  placeholder: (_, _) => const SizedBox(
                    height: 180,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Round outlined icon buttons under the title (approved mockup).
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.bookmarked,
    required this.commentCount,
    required this.onShare,
    required this.onBookmark,
    required this.onTextSize,
    required this.onComments,
  });

  final bool bookmarked;
  final int? commentCount;
  final VoidCallback onShare;
  final VoidCallback onBookmark;
  final VoidCallback onTextSize;
  final VoidCallback onComments;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.blueSoft : AppColors.blue;

    Widget action({
      required String tooltip,
      required Widget icon,
      required VoidCallback onTap,
    }) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        color: color,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        icon: icon,
      );
    }

    // Four equal quarters across the screen, each icon centred in its own.
    return Row(
      children: [
        Expanded(
          child: Center(
            child: action(
              tooltip: context.l10n.share,
              onTap: onShare,
              icon: const Icon(Icons.ios_share, size: 24),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: action(
              tooltip: bookmarked ? context.l10n.removeFromBookmarks : context.l10n.addToBookmarks,
              onTap: onBookmark,
              icon: Icon(
                bookmarked ? Icons.bookmark : Icons.bookmark_border,
                size: 25,
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: action(
              tooltip: context.l10n.textSize,
              onTap: onTextSize,
              icon: Text(
                'Aa',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            // Without a count (offline, still loading) — just the icon.
            child: commentCount == null
                ? action(
                    tooltip: context.l10n.comments,
                    onTap: onComments,
                    icon: const Icon(Icons.chat_bubble_outline, size: 23),
                  )
                : TextButton.icon(
                    onPressed: onComments,
                    style: TextButton.styleFrom(
                      foregroundColor: color,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline, size: 23),
                    label: Text(
                      '$commentCount',
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
