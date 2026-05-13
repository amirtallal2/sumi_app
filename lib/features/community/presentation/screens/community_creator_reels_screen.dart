import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';

class CommunityCreatorReelsScreen extends StatefulWidget {
  const CommunityCreatorReelsScreen({
    super.key,
    required this.profile,
    this.initialIndex = 0,
  });

  final CommunityCreatorProfile profile;
  final int initialIndex;

  @override
  State<CommunityCreatorReelsScreen> createState() =>
      _CommunityCreatorReelsScreenState();
}

class _CommunityCreatorReelsScreenState
    extends State<CommunityCreatorReelsScreen> {
  late final PageController _pageController;
  VideoPlayerController? _videoController;
  Timer? _reactionTimer;
  int _currentIndex = 0;
  bool _showReaction = false;
  bool _isPlaying = true;
  final Set<int> _likedReels = <int>{};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(
      0,
      widget.profile.reels.length - 1,
    );
    _pageController = PageController(initialPage: _currentIndex);
    _loadVideo(_currentIndex);
  }

  @override
  void dispose() {
    _reactionTimer?.cancel();
    _pageController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _loadVideo(int index) async {
    final oldController = _videoController;
    _videoController = null;
    _isPlaying = true;
    setState(() {});

    await oldController?.dispose();

    final source = widget.profile.reels[index].videoUrl;
    final controller = source.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(source))
        : VideoPlayerController.asset(source);

    _videoController = controller;

    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      controller.addListener(_handleVideoTick);
    } catch (_) {
      if (!mounted) {
        return;
      }
    }

    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _handleVideoTick() {
    final controller = _videoController;
    if (!mounted || controller == null) {
      return;
    }

    final playing = controller.value.isPlaying;
    if (playing != _isPlaying) {
      setState(() => _isPlaying = playing);
    } else {
      setState(() {});
    }
  }

  void _togglePlayback() {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
  }

  void _likeCurrent() {
    _reactionTimer?.cancel();
    setState(() {
      _likedReels.add(_currentIndex);
      _showReaction = true;
    });

    _reactionTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) {
        return;
      }
      setState(() => _showReaction = false);
    });
  }

  Duration get _position => _videoController?.value.position ?? Duration.zero;

  Duration get _duration =>
      _videoController?.value.duration ?? const Duration(seconds: 1);

  double get _progress {
    final total = _duration.inMilliseconds;
    if (total <= 0) {
      return 0;
    }
    return (_position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  String _formatDuration(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final controller = _videoController;
    final liked = _likedReels.contains(_currentIndex);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            GestureDetector(
              onDoubleTap: _likeCurrent,
              onTap: _togglePlayback,
              child: PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: widget.profile.reels.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                  _loadVideo(index);
                },
                itemBuilder: (context, index) {
                  final reel = widget.profile.reels[index];
                  final isCurrent = index == _currentIndex;

                  return _CreatorReelPage(
                    profile: widget.profile,
                    reel: reel,
                    isCurrent: isCurrent,
                    controller: isCurrent ? controller : null,
                    progress: isCurrent ? _progress : 0,
                    timeLabel: isCurrent
                        ? '${_formatDuration(_position)} / ${_formatDuration(_duration)}'
                        : reel.duration,
                    liked: isCurrent && liked,
                    onClose: () => Navigator.of(context).maybePop(),
                    onLikePressed: _likeCurrent,
                    onProfileTap: () async {
                      final navigator = Navigator.of(context);
                      await _videoController?.pause();
                      if (!mounted) {
                        return;
                      }
                      await navigator.pushNamed(
                        AppRoutes.communityCreator,
                        arguments: widget.profile,
                      );
                      if (!mounted) {
                        return;
                      }
                      final controller = _videoController;
                      if (controller != null &&
                          controller.value.isInitialized) {
                        await controller.play();
                      }
                    },
                  );
                },
              ),
            ),
            IgnorePointer(
              ignoring: !_showReaction,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _showReaction ? 1 : 0,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.18),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 138,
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

class _CreatorReelPage extends StatelessWidget {
  const _CreatorReelPage({
    required this.profile,
    required this.reel,
    required this.isCurrent,
    required this.controller,
    required this.progress,
    required this.timeLabel,
    required this.liked,
    required this.onClose,
    required this.onLikePressed,
    required this.onProfileTap,
  });

  final CommunityCreatorProfile profile;
  final CommunityCreatorReel reel;
  final bool isCurrent;
  final VideoPlayerController? controller;
  final double progress;
  final String timeLabel;
  final bool liked;
  final VoidCallback onClose;
  final VoidCallback onLikePressed;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final isReady = controller?.value.isInitialized ?? false;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (isReady)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller!.value.size.width,
              height: controller!.value.size.height,
              child: VideoPlayer(controller!),
            ),
          )
        else
          Image.asset(reel.imagePath, fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.12),
                Colors.black.withValues(alpha: 0.06),
                Colors.black.withValues(alpha: 0.76),
              ],
              stops: const [0, 0.4, 1],
            ),
          ),
        ),
        if (!isReady && isCurrent)
          const Center(child: CircularProgressIndicator(color: Colors.white)),
        SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Positioned(
                top: 18,
                right: 24,
                child: InkWell(
                  onTap: onClose,
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xA4939FA6),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 24,
                bottom: 216,
                child: Column(
                  children: [
                    _ReelActionButton(
                      icon: liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      value: liked ? '241' : '240',
                      onTap: onLikePressed,
                    ),
                    const SizedBox(height: 16),
                    const _ReelActionButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      value: '22',
                    ),
                    const SizedBox(height: 16),
                    const _ReelActionButton(
                      icon: Icons.share_outlined,
                      value: '644',
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warningBackground,
                            borderRadius: BorderRadius.circular(48),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '4.3',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: const Color(0xFF313131),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(width: 5),
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.accentOrange,
                                size: 12,
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Expanded(
                          flex: 2,
                          child: InkWell(
                            onTap: onProfileTap,
                            borderRadius: BorderRadius.circular(24),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: Colors.white,
                                              ),
                                            ),
                                            child: Text(
                                              'صانع محتوى',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: Colors.white,
                                                    fontSize: 8,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              profile.name,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.right,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: Colors.white,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        profile.role,
                                        textAlign: TextAlign.right,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppColors.border,
                                              fontSize: 8,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 59,
                                  height: 59,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white),
                                    image: DecorationImage(
                                      image: AssetImage(profile.avatarPath),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      profile.description.replaceFirst(' عرض المزيد', ''),
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '3.7 ألف مشاهدة',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      timeLabel,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 2,
                        backgroundColor: Colors.white.withValues(alpha: 0.35),
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReelActionButton extends StatelessWidget {
  const _ReelActionButton({
    required this.icon,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(123),
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.26),
              borderRadius: BorderRadius.circular(123),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
