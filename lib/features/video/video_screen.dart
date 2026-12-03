import 'package:cached_network_image/cached_network_image.dart';
import 'package:chrysotile_app/core/storage/offline_store.dart';
import 'package:chrysotile_app/features/feed/article_screen.dart';
import 'package:chrysotile_app/features/video/video_sources.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Test build only: vertical video feed with an A/B switch between YouTube
/// Shorts and our own files, to compare them on a real phone.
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
    final source = ref.watch(videoSourceProvider);
    final clips = ref.watch(videoClipsProvider(source));

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            // Nothing of ours may cover the YouTube player, the header too.
            top: source == VideoSource.youtube
                ? MediaQuery.paddingOf(context).top + 56
                : 0,
            child: clips.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (e, _) => _Message(
                'Не удалось загрузить видео.\n$e',
                onRetry: () => ref.invalidate(videoClipsProvider(source)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return _Message(
                    source == VideoSource.files
                        ? 'Для варианта B пока нет роликов: список файлов не задан.'
                        : 'На канале пока нет Shorts.',
                  );
                }
                return PageView.builder(
                  controller: _pages,
                  scrollDirection: Axis.vertical,
                  itemCount: items.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (_, i) => _ClipPage(
                    key: ValueKey('${source.name}-$i'),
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
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    const Text(
                      'Видео',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        shadows: [Shadow(blurRadius: 4)],
                      ),
                    ),
                    const Spacer(),
                    SegmentedButton<VideoSource>(
                      style: SegmentedButton.styleFrom(
                        backgroundColor: Colors.black45,
                        foregroundColor: Colors.white,
                        selectedBackgroundColor: Colors.white,
                        selectedForegroundColor: Colors.black,
                        visualDensity: VisualDensity.compact,
                      ),
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: VideoSource.youtube,
                          label: Text('A · YouTube'),
                        ),
                        ButtonSegment(
                          value: VideoSource.files,
                          label: Text('B · Файлы'),
                        ),
                      ],
                      selected: {source},
                      onSelectionChanged: (v) {
                        setState(() => _index = 0);
                        if (_pages.hasClients) {
                          _pages.jumpToPage(0);
                        }
                        ref.read(videoSourceProvider.notifier).state = v.first;
                      },
                    ),
                  ],
                ),
              ),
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
  VideoPlayerController? _file;
  bool _muted = false;
  bool _liked = false;
  final _stopwatch = Stopwatch();
  Duration? _startup;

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
    _stopwatch
      ..reset()
      ..start();
    final clip = widget.clip;
    if (clip.youtubeId != null) {
      final c = YoutubePlayerController.fromVideoId(
        videoId: clip.youtubeId!,
        autoPlay: true,
        // YouTube's own player as is: its controls and branding stay
        // visible and nothing of ours covers it (YouTube API policies).
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
          strictRelatedVideos: true,
          enableCaption: false,
          interfaceLanguage: 'ru',
        ),
      );
      c.listen((v) {
        if (_startup == null && v.playerState == PlayerState.playing) {
          setState(() => _startup = _stopwatch.elapsed);
        }
        if (v.playerState == PlayerState.ended) {
          widget.onEnded?.call(); // like Shorts: on to the next clip
        }
      });
      setState(() => _yt = c);
    } else if (clip.fileUrl != null) {
      final c = VideoPlayerController.networkUrl(Uri.parse(clip.fileUrl!));
      setState(() => _file = c);
      c.initialize().then((_) {
        if (!mounted || _file != c) {
          return;
        }
        c
          ..setLooping(true)
          ..play();
        setState(() => _startup = _stopwatch.elapsed);
      });
    }
  }

  void _stop() {
    _yt?.close();
    _file?.dispose();
    setState(() {
      _yt = null;
      _file = null;
      _startup = null;
    });
  }

  @override
  void dispose() {
    _yt?.close();
    _file?.dispose();
    super.dispose();
  }

  void _toggleSound() {
    setState(() => _muted = !_muted);
    if (_yt != null) {
      _muted ? _yt!.mute() : _yt!.unMute();
    }
    _file?.setVolume(_muted ? 0 : 1);
  }

  List<Widget> _actions(BuildContext context, {bool sound = true}) {
    final clip = widget.clip;
    return [
      _Action(
        icon: _liked ? Icons.favorite : Icons.favorite_border,
        color: _liked ? const Color(0xFFFF6B6B) : Colors.white,
        label: 'Нравится',
        onTap: () => setState(() => _liked = !_liked),
      ),
      if (clip.shareUrl != null)
        _Action(
          icon: Icons.ios_share,
          label: 'Поделиться',
          onTap: () => SharePlus.instance.share(
            ShareParams(text: '${clip.title}\n${clip.shareUrl}'),
          ),
        ),
      if (clip.articleId != null)
        _Action(
          icon: Icons.article_outlined,
          label: 'Статья',
          onTap: () => openArticle(context, clip.articleId!),
        ),
      if (clip.instagramUrl != null)
        _Action(
          icon: Icons.camera_alt_outlined,
          label: 'Instagram',
          onTap: () => launchUrl(
            Uri.parse(clip.instagramUrl!),
            mode: LaunchMode.externalApplication,
          ),
        ),
      if (sound)
        _Action(
          icon: _muted ? Icons.volume_off : Icons.volume_up,
          label: _muted ? 'Включить звук' : 'Выключить звук',
          onTap: _toggleSound,
        ),
    ];
  }

  Widget _info() {
    final clip = widget.clip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Хризотил КМ · ${clip.date}',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            shadows: [Shadow(blurRadius: 4)],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          clip.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            shadows: [Shadow(blurRadius: 6)],
          ),
        ),
        if (_startup != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              // Test build: how long until the clip started playing.
              'старт: ${(_startup!.inMilliseconds / 1000).toStringAsFixed(1)} с',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
      ],
    );
  }

  /// Variant A: the YouTube player alone in its area, our part below it.
  Widget _buildYoutube(BuildContext context) {
    Widget player;
    if (_yt != null) {
      final yt = YoutubePlayer(
        controller: _yt!,
        aspectRatio: 9 / 16,
        enableFullScreenOnVerticalDrag: false,
        backgroundColor: Colors.black,
      );
      // The plugin draws the web player in the nearest Overlay: keep it in
      // this page's own Overlay so it never spills over the app.
      player = Overlay(
        initialEntries: [OverlayEntry(builder: (_) => Center(child: yt))],
      );
    } else {
      player = _Poster(widget.clip.posterUrl);
    }
    return ColoredBox(
      color: Colors.black,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(aspectRatio: 9 / 16, child: player),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: _info()),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final a in _actions(context, sound: false))
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: a,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clip.youtubeId != null) {
      return _buildYoutube(context);
    }
    final clip = widget.clip;
    Widget player;
    if (_file != null && _file!.value.isInitialized) {
      player = SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: _file!.value.size.width,
            height: _file!.value.size.height,
            child: VideoPlayer(_file!),
          ),
        ),
      );
    } else {
      player = _Poster(clip.posterUrl);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleSound,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: Colors.black,
            child: Center(child: player),
          ),
          Positioned(
            right: 12,
            bottom: 110,
            child: Column(children: _actions(context)),
          ),
          Positioned(left: 16, right: 84, bottom: 24, child: _info()),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.black45,
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: label,
          onPressed: onTap,
          icon: Icon(icon, color: color, size: 26),
          constraints: const BoxConstraints(minWidth: 50, minHeight: 50),
        ),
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
              TextButton(onPressed: onRetry, child: const Text('Повторить')),
          ],
        ),
      ),
    );
  }
}
