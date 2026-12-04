import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chrysotile_app/core/storage/offline_store.dart';
import 'package:chrysotile_app/core/models/post_models.dart';
import 'package:chrysotile_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:chrysotile_app/shared/widgets/readable_width.dart';

/// Current text scale (system "Larger Text" x in-app A/A/A), used to size
/// fixed-height cards so large fonts never overflow.
double textScaleOf(BuildContext context) {
  return MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.9).toDouble();
}

/// Crop anchor for news photos: centre, slightly above the middle — faces
/// are usually in the upper part, so heads are not cut off.
const newsImageAlignment = Alignment(0, -0.35);

/// Crop anchor: the editor's focal point when set, otherwise slightly above
/// the middle.
Alignment imageAlignment(PostImage image) {
  if (!image.hasFocal) {
    return newsImageAlignment;
  }
  return Alignment(image.focalX! * 2 - 1, image.focalY! * 2 - 1);
}

Widget _networkImage(
  PostImage image,
  Color placeholder, {
  BoxFit fit = BoxFit.cover,
}) {
  return CachedNetworkImage(
    cacheManager: AppImageCache.instance,
    imageUrl: image.url,
    fit: fit,
    alignment: imageAlignment(image),
    placeholder: (_, _) => Container(color: placeholder),
    errorWidget: (_, _, _) => Container(color: placeholder),
  );
}

class PostImageFrame extends StatelessWidget {
  const PostImageFrame({
    super.key,
    required this.image,
    this.aspectRatio = 16 / 9,
    this.dateLabel,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
  });

  /// Article hero: the photo in its own proportions, never cropped. Very
  /// tall photos are shown whole inside a 4:5 box instead of a huge frame.
  factory PostImageFrame.natural({
    Key? key,
    required PostImage image,
    double borderRadius = 14,
  }) {
    final ratio = image.width > 0 && image.height > 0
        ? image.width / image.height
        : 16 / 9;
    return PostImageFrame(
      key: key,
      image: image,
      aspectRatio: ratio.clamp(0.8, 2.4).toDouble(),
      borderRadius: borderRadius,
      fit: ratio < 0.8 ? BoxFit.contain : BoxFit.cover,
    );
  }

  final PostImage image;
  final double aspectRatio;
  final String? dateLabel;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholder = isDark
        ? AppColors.darkBorder
        : AppColors.thumbnailPlaceholder;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image.hasUrl)
              _networkImage(image, placeholder, fit: fit)
            else
              Container(color: placeholder),
            if (dateLabel != null && dateLabel!.isNotEmpty)
              Positioned(
                left: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    dateLabel!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge(this.post);

  final PostCard post;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final category = post.categories.isNotEmpty
        ? post.categories.first.name
        : context.l10n.news;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.blue.withValues(alpha: 0.25)
            : AppColors.categoryBadge,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        category,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.blueSoft : AppColors.blue,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow(this.post);

  final PostCard post;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final metaColor = isDark
        ? AppColors.darkTextSoft
        : Colors.black.withValues(alpha: 0.6);
    const style = TextStyle(fontSize: 13, fontWeight: FontWeight.w500);

    return Row(
      children: [
        Icon(Icons.calendar_today_outlined, size: 14, color: metaColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            post.dateDisplay.isNotEmpty
                ? post.dateDisplay
                : context.l10n.dateFallback,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(color: metaColor),
          ),
        ),
        const SizedBox(width: 10),
        Icon(Icons.remove_red_eye_outlined, size: 16, color: metaColor),
        const SizedBox(width: 4),
        Text('${post.views}', style: style.copyWith(color: metaColor)),
      ],
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({required this.filled, required this.onTap});

  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      tooltip: filled ? context.l10n.removeFromNotes : context.l10n.save,
      icon: Icon(
        filled ? Icons.bookmark : Icons.bookmark_border,
        size: 26,
        color: filled
            ? AppColors.bookmarkFilled
            : (isDark ? AppColors.darkTextSoft : Colors.black54),
      ),
    );
  }
}

/// Big photo lead story ("Главное").
class HeroTodayCard extends StatelessWidget {
  const HeroTodayCard({super.key, required this.post, required this.onTap});

  final PostCard post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = post.image.hasUrl ? post.image : post.thumbnail;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholder = isDark
        ? AppColors.darkBorder
        : AppColors.thumbnailPlaceholder;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          // Square on phones; on tablets a square lead photo would fill the
          // whole screen, so it becomes a wide banner.
          aspectRatio: !isTwoColumn(context)
              ? 1.0
              // iPad landscape: a lower banner so the feed shows below it.
              : MediaQuery.orientationOf(context) == Orientation.landscape
              ? 3.0
              : 2.1,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image.hasUrl)
                _networkImage(image, placeholder)
              else
                Container(color: placeholder),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xDD000000)],
                    stops: [0.35, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                top: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.blue.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    context.l10n.badgeNew,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title.isNotEmpty
                          ? post.title
                          : context.l10n.newsItemFallback,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${post.dateDisplay}  ·  ${context.l10n.viewsShort(post.views)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Large card: photo on top, big headline below.
class BigNewsCard extends StatelessWidget {
  const BigNewsCard({
    super.key,
    required this.post,
    required this.onTap,
    required this.bookmarked,
    required this.onBookmarkTap,
    this.height,
  });

  final PostCard post;
  final VoidCallback onTap;
  final bool bookmarked;
  final VoidCallback onBookmarkTap;

  /// Fixed card height (iPad lead story next to a column of list cards):
  /// the photo takes whatever the text leaves, so both columns end level.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = post.image.hasUrl ? post.image : post.thumbnail;
    final photo = image.hasUrl
        ? _networkImage(image, placeholder(isDark))
        : Container(color: placeholder(isDark));
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    final card = Padding(
      padding: EdgeInsets.only(bottom: height == null ? 16 : 0),
      child: Material(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (height != null)
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: SizedBox(width: double.infinity, child: photo),
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    child: AspectRatio(aspectRatio: 16 / 10, child: photo),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 6, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CategoryBadge(post),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          post.title.isNotEmpty
                              ? post.title
                              : context.l10n.newsItemFallback,
                          maxLines: height == null ? 5 : 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: isDark ? AppColors.darkText : Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(child: _MetaRow(post)),
                          _BookmarkButton(
                            filled: bookmarked,
                            onTap: onBookmarkTap,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return height == null ? card : SizedBox(height: height, child: card);
  }

  static Color placeholder(bool isDark) =>
      isDark ? AppColors.darkBorder : AppColors.thumbnailPlaceholder;
}

/// Two compact cards side by side.
class NewsPairRow extends StatelessWidget {
  const NewsPairRow({super.key, required this.posts, required this.onTap});

  final List<PostCard> posts;
  final void Function(PostCard post) onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        // Two cards on phones; tablets pass three or four.
        children: [
          for (var k = 0; k < (posts.length < 2 ? 2 : posts.length); k++) ...[
            if (k > 0) const SizedBox(width: 12),
            Expanded(
              child: k < posts.length
                  ? _GridCard(post: posts[k], onTap: () => onTap(posts[k]))
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}

class _GridCard extends StatelessWidget {
  const _GridCard({required this.post, required this.onTap});

  final PostCard post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = post.image.hasUrl ? post.image : post.thumbnail;
    final placeholder = isDark
        ? AppColors.darkBorder
        : AppColors.thumbnailPlaceholder;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: image.hasUrl
                  ? _networkImage(image, placeholder)
                  : Container(color: placeholder),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            post.title.isNotEmpty ? post.title : context.l10n.newsItemFallback,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: isDark ? AppColors.darkText : Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            post.dateDisplay,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.darkTextSoft
                  : Colors.black.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal swipeable strip of stories.
class NewsCarousel extends StatelessWidget {
  const NewsCarousel({
    super.key,
    required this.title,
    required this.posts,
    required this.onTap,
  });

  final String title;
  final List<PostCard> posts;
  final void Function(PostCard post) onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scale = textScaleOf(context);
    final height = 150 + 36 + 3 * 20.0 * scale;
    final placeholder = isDark
        ? AppColors.darkBorder
        : AppColors.thumbnailPlaceholder;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkText : Colors.black,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: posts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final post = posts[index];
                final image = post.image.hasUrl ? post.image : post.thumbnail;
                return GestureDetector(
                  onTap: () => onTap(post),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 250,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 150,
                            width: 250,
                            child: image.hasUrl
                                ? _networkImage(image, placeholder)
                                : Container(color: placeholder),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(
                            post.title.isNotEmpty
                                ? post.title
                                : context.l10n.newsItemFallback,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                              color: isDark ? AppColors.darkText : Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class NewsListCard extends StatelessWidget {
  /// Height of a card with a photo (without the 12 pt gap below it).
  static double heightFor(BuildContext context) {
    final scale = textScaleOf(context);
    return isTwoColumn(context)
        ? (140.0 * scale).clamp(140.0, 240.0).toDouble()
        : (112.0 * scale).clamp(112.0, 190.0).toDouble();
  }

  const NewsListCard({
    super.key,
    required this.post,
    required this.onTap,
    this.bookmarked = false,
    this.onBookmarkTap,
    this.forceBookmarkedStyle = false,
  });

  final PostCard post;
  final VoidCallback onTap;
  final bool bookmarked;
  final VoidCallback? onBookmarkTap;
  final bool forceBookmarkedStyle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = post.thumbnail.hasUrl ? post.thumbnail : post.image;
    final hasImage = image.hasUrl;
    final showFilled = bookmarked || forceBookmarkedStyle;
    final placeholder = isDark
        ? AppColors.darkBorder
        : AppColors.thumbnailPlaceholder;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final scale = textScaleOf(context);
    // Height grows with the text size so nothing is clipped or overlaps;
    // the thumbnail itself stays a fixed 4:3 so all cards line up.
    // iPad: a taller card and a bigger photo, so three lines of the larger
    // tablet text always fit.
    final tablet = isTwoColumn(context);
    final cardHeight = heightFor(context);
    final thumbWidth = tablet ? 160.0 : 120.0;

    final titleStyle = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.25,
      color: isDark ? AppColors.darkText : Colors.black,
    );

    final bookmark = onBookmarkTap == null
        ? const SizedBox(width: 8)
        : _BookmarkButton(filled: showFilled, onTap: onBookmarkTap!);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 0.5),
            ),
            child: hasImage
                ? SizedBox(
                    height: cardHeight,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: thumbWidth,
                              height: thumbWidth * 3 / 4,
                              child: _networkImage(image, placeholder),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _CategoryBadge(post),
                                const SizedBox(height: 4),
                                Expanded(
                                  // As many whole lines as fit (up to 3), so
                                  // the last one ends with «…» instead of
                                  // being cut in half.
                                  child: LayoutBuilder(
                                    builder: (context, box) {
                                      final line = MediaQuery.textScalerOf(
                                        context,
                                      ).scale(16 * 1.25);
                                      final lines = (box.maxHeight / line)
                                          .floor()
                                          .clamp(1, 3);
                                      return Text(
                                        post.title.isNotEmpty
                                            ? post.title
                                            : context.l10n.newsItemFallback,
                                        maxLines: lines,
                                        overflow: TextOverflow.ellipsis,
                                        style: titleStyle,
                                      );
                                    },
                                  ),
                                ),
                                _MetaRow(post),
                              ],
                            ),
                          ),
                        ),
                        bookmark,
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _CategoryBadge(post),
                              const SizedBox(height: 6),
                              Text(
                                post.title.isNotEmpty
                                    ? post.title
                                    : context.l10n.newsItemFallback,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: titleStyle,
                              ),
                              const SizedBox(height: 8),
                              _MetaRow(post),
                            ],
                          ),
                        ),
                        bookmark,
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Legacy lead card — prefers [HeroTodayCard] on home.
class LeadPostCard extends StatelessWidget {
  const LeadPostCard({super.key, required this.post, required this.onTap});

  final PostCard post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HeroTodayCard(post: post, onTap: onTap);
  }
}

/// Compact tile — maps to [NewsListCard] without bookmark action.
class CompactPostTile extends StatelessWidget {
  const CompactPostTile({super.key, required this.post, required this.onTap});

  final PostCard post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NewsListCard(post: post, onTap: onTap);
  }
}
