import 'package:cached_network_image/cached_network_image.dart';
import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:chrysotile_app/core/storage/offline_store.dart';
import 'package:chrysotile_app/features/video/video_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Header height (title only): every other point goes to the player.
const _headerHeight = 44.0;

/// «Видео»: vertical feed of the newspaper's YouTube Shorts. Swipe up for
/// the next clip; a clip that ends moves on by itself, like Shorts.
class VideoScreen extends ConsumerStatefulWidget {
  const VideoScreen({super.key});

  @override
  ConsumerState<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends ConsumerState<VideoScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clips = ref.watch(shortsProvider);
    final l = context.l10n;
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          SizedBox(height: top),
          SizedBox(
            height: _headerHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l.videoTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          // Nothing of ours is drawn over the YouTube player (YouTube API
          // policies): the header is above it, actions below when they fit.
          Expanded(
            child: clips.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (e, _) => _Message(
                l.videoLoadFailed,
                onRetry: () => ref.invalidate(shortsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return _Message(l.videoEmpty);
                }
                return PageView.builder(
                  controller: _pages,
                  scrollDirection: Axis.vertical,
                  itemCount: items.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (_, i) => _ClipPage(
                    key: ValueKey(items[i].youtubeId),
                    clip: items[i],
                    active: i == _index,
                    onEnded: i + 1 < items.length
                        ? () => _pages.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOut,
                          )
                        : null,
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

class _ClipPage extends StatefulWidget {
  const _ClipPage({
    super.key,
    required this.clip,
    required this.active,
    this.onEnded,
  });

  final VideoClip clip;
  final bool active;
  final VoidCallback? onEnded;

  @override
  State<_ClipPage> createState() => _ClipPageState();
}

class _ClipPageState extends State<_ClipPage> {
  YoutubePlayerController? _yt;
  bool _playing = false;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) {
      _start();
    }
  }

  @override
  void didUpdateWidget(covariant _ClipPage old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      _start();
    } else if (!widget.active && old.active) {
      _stop();
    }
  }

  /// Only the visible clip holds a player — keeps memory and traffic low.
  void _start() {
    final c = YoutubePlayerController.fromVideoId(
      videoId: widget.clip.youtubeId,
      autoPlay: true,
      // YouTube's own player as is: its controls and branding stay visible.
      params: YoutubePlayerParams(
        showControls: true,
        // The player already takes the full width; YouTube's fullscreen
        // does not fit inside the app's page.
        showFullscreenButton: false,
        strictRelatedVideos: true,
        enableCaption: false,
        interfaceLanguage: L10n.current.localeName,
      ),
    );
    c.listen((v) {
      if (!_playing && v.playerState == PlayerState.playing && mounted) {
        setState(() => _playing = true);
      }
      if (v.playerState == PlayerState.ended) {
        widget.onEnded?.call();
      }
    });
    setState(() => _yt = c);
  }

  void _stop() {
    _yt?.close();
    setState(() {
      _yt = null;
      _playing = false;
    });
  }

  @override
  void dispose() {
    _yt?.close();
    super.dispose();
  }

  List<Widget> _actions(BuildContext context) {
    final l = context.l10n;
    final clip = widget.clip;
    return [
      IconButton(
        tooltip: l.like,
        onPressed: () => setState(() => _liked = !_liked),
        icon: Icon(
          _liked ? Icons.favorite : Icons.favorite_border,
          color: _liked ? const Color(0xFFFF6B6B) : Colors.white,
          size: 26,
        ),
      ),
      if (clip.shareUrl != null)
        IconButton(
          tooltip: l.share,
          onPressed: () => SharePlus.instance.share(
            ShareParams(text: '${clip.title}\n${clip.shareUrl}'),
          ),
          icon: const Icon(Icons.ios_share, color: Colors.white, size: 26),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final clip = widget.clip;
    Widget player;
    if (_yt != null) {
      final yt = YoutubePlayer(
        controller: _yt!,
        aspectRatio: 9 / 16,
        enableFullScreenOnVerticalDrag: false,
        // Its fullscreen uses whole-screen coordinates, but the player lives
        // in this page's Overlay: in landscape (iPad, Duo, a turned iPhone)
        // only a sliver of it would show. Our page already sizes it.
        autoFullScreen: false,
        backgroundColor: Colors.black,
      );
      // The plugin draws the web player in the nearest Overlay: keep it in
      // this page's own Overlay so it never spills over the app. Our poster
      // covers only the loading black screen and goes once YouTube plays.
      player = Stack(
        fit: StackFit.expand,
        children: [
          Overlay(
            initialEntries: [OverlayEntry(builder: (_) => Center(child: yt))],
          ),
          if (!_playing)
            IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Poster(clip.posterUrl),
                  const Center(
                    child: CircularProgressIndicator(color: Colors.white70),
                  ),
                ],
              ),
            ),
        ],
      );
    } else {
      player = _Poster(clip.posterUrl);
    }

    final info = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  clip.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Хризотил КМ · ${clip.date}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          ..._actions(context),
        ],
      ),
    );

    return ColoredBox(
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, box) {
          // As large as the screen allows: full width at 9:16. Our title and
          // actions go below only if there is room; YouTube shows the title.
          const infoHeight = 64.0;
          var w = box.maxWidth;
          var h = w * 16 / 9;
          final showInfo = h + infoHeight <= box.maxHeight;
          if (h > box.maxHeight) {
            h = box.maxHeight;
            w = h * 9 / 16;
          }
          return Column(
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    w < box.maxWidth - 1 ? 12 : 0,
                  ),
                  child: SizedBox(width: w, height: h, child: player),
                ),
              ),
              if (showInfo) info,
            ],
          );
        },
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster(this.url);

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return const SizedBox.shrink();
    }
    return CachedNetworkImage(
      imageUrl: url!,
      cacheManager: AppImageCache.instance,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ),
      ),
    );
  }
}
