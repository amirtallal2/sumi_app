import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/data/community_data.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  static const _reels = <_ReelItem>[
    _ReelItem(
      imagePath: 'assets/images/home/hero_card_4.png',
      videoUrl: 'assets/videos/butterfly.mp4',
      avatarPath: 'assets/images/home/avatar.png',
      creator: 'أميرة محمد',
      specialty: 'تصميم الأزياء و الفاشون ديزاين',
      profileRouteName: AppRoutes.communityProfile,
      description:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى.',
      views: '3.7 ألف مشاهدة',
      time: '02:21 / 01:32',
      rating: '4.3',
      likes: '240',
      commentsCount: '0',
      shares: '644',
      progress: 0.52,
      comments: [],
    ),
    _ReelItem(
      imagePath: 'assets/images/home/hero_card_2.png',
      videoUrl: 'assets/videos/bee.mp4',
      avatarPath: 'assets/images/home/avatar.png',
      creator: 'أميرة محمد',
      specialty: 'تصميم الأزياء و الفاشون ديزاين',
      profileRouteName: AppRoutes.communityProfile,
      description:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى.',
      views: '3.7 ألف مشاهدة',
      time: '02:21 / 01:32',
      rating: '4.3',
      likes: '240',
      commentsCount: '22',
      shares: '644',
      progress: 0.52,
      comments: [
        _CommentItem(
          author: 'طارق سليمان',
          date: '25/5/2023',
          body:
              'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد النص..',
          likes: '1400',
          dislikes: '260',
          profileRouteName: AppRoutes.communityProfile,
          liked: false,
          disliked: true,
        ),
        _CommentItem(
          author: 'ياسر ايوب',
          date: '25/5/2023',
          body:
              'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد النص..',
          likes: '1400',
          dislikes: '260',
          profileRouteName: AppRoutes.communityProfile,
          liked: true,
          disliked: false,
        ),
      ],
    ),
    _ReelItem(
      imagePath: 'assets/images/home/hero_card_3.png',
      videoUrl: 'assets/videos/butterfly.mp4',
      avatarPath: 'assets/images/community/content_creator_avatar.png',
      creator: 'شمس الأميره',
      specialty: 'الجلسات المنزلية والعناية اليومية',
      profileRouteName: AppRoutes.communityCreator,
      description:
          'لقطات قصيرة ونصائح سريعة من المجتمع تساعدك تكتشفي خدمات ومنتجات تناسب يومك ومناسباتك.',
      views: '5.1 ألف مشاهدة',
      time: '01:12 / 00:43',
      rating: '4.8',
      likes: '378',
      commentsCount: '6',
      shares: '514',
      progress: 0.74,
      comments: [
        _CommentItem(
          author: 'ليان الشريف',
          date: '17/4/2026',
          body:
              'المحتوى جميل وسريع ومفيد، خصوصًا فكرة عرض الخدمة مع السعر في نفس الفيديو.',
          likes: '96',
          dislikes: '2',
          profileRouteName: AppRoutes.communityProfile,
          liked: true,
          disliked: false,
        ),
      ],
    ),
  ];

  late final PageController _pageController;
  VideoPlayerController? _videoController;
  Timer? _reactionTimer;
  int _currentIndex = 0;
  bool _showReactionOverlay = false;
  bool _isPlaying = true;
  final Set<int> _likedReels = <int>{};
  final Set<int> _savedReels = <int>{};
  final Set<int> _hiddenReels = <int>{};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadVideo(_currentIndex);
  }

  @override
  void dispose() {
    _reactionTimer?.cancel();
    _pageController.dispose();
    _videoController?.removeListener(_handleVideoTick);
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _loadVideo(int index) async {
    final previous = _videoController;
    _videoController = null;
    _isPlaying = true;
    setState(() {});

    previous?.removeListener(_handleVideoTick);
    await previous?.dispose();

    final source = _reels[index].videoUrl;
    final controller = source.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(source))
        : VideoPlayerController.asset(source);

    _videoController = controller;

    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      controller.addListener(_handleVideoTick);
    } catch (_) {}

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
      return;
    }

    setState(() {});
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
    setState(() => _isPlaying = controller.value.isPlaying);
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

  void _triggerReactionOverlay() {
    _reactionTimer?.cancel();
    setState(() {
      _showReactionOverlay = true;
      _likedReels.add(_currentIndex);
    });
    _reactionTimer = Timer(const Duration(milliseconds: 750), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _showReactionOverlay = false;
      });
    });
  }

  Future<void> _handleClose() async {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    navigator.pushReplacementNamed(AppRoutes.home);
  }

  Future<void> _showMoreSheet() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final textTheme = Theme.of(context).textTheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'خيارات الفيديو',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _MoreSheetTile(
                  icon: Icons.bookmark_border_rounded,
                  title: _savedReels.contains(_currentIndex)
                      ? 'إزالة من المحفوظات'
                      : 'حفظ الفيديو',
                  onTap: () => Navigator.of(context).pop('save'),
                ),
                _MoreSheetTile(
                  icon: Icons.ios_share_rounded,
                  title: 'نسخ الرابط',
                  onTap: () => Navigator.of(context).pop('copy'),
                ),
                _MoreSheetTile(
                  icon: Icons.visibility_off_outlined,
                  title: 'إخفاء الفيديو',
                  onTap: () => Navigator.of(context).pop('hide'),
                ),
                _MoreSheetTile(
                  icon: Icons.flag_outlined,
                  title: 'الإبلاغ عن المحتوى',
                  onTap: () => Navigator.of(context).pop('report'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case 'save':
        setState(() {
          if (_savedReels.contains(_currentIndex)) {
            _savedReels.remove(_currentIndex);
          } else {
            _savedReels.add(_currentIndex);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _savedReels.contains(_currentIndex)
                  ? 'تم حفظ الفيديو'
                  : 'تمت إزالة الفيديو من المحفوظات',
            ),
          ),
        );
      case 'copy':
        await Clipboard.setData(
          ClipboardData(
            text:
                'https://sumi.app/reels/${_reels[_currentIndex].creator}/${_currentIndex + 1}',
          ),
        );
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الفيديو')));
      case 'hide':
        setState(() {
          _hiddenReels.add(_currentIndex);
        });
        if (_hiddenReels.length >= _reels.length) {
          await _handleClose();
          return;
        }
        final nextIndex = _nextVisibleIndex(_currentIndex);
        if (nextIndex != null) {
          await _pageController.animateToPage(
            nextIndex,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          );
        }
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم إخفاء الفيديو')));
      case 'report':
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم إرسال البلاغ')));
    }
  }

  Future<void> _showCommentsSheet(_ReelItem reel) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _CommentsSheet(reel: reel);
      },
    );
  }

  int? _nextVisibleIndex(int currentIndex) {
    for (var offset = 1; offset < _reels.length; offset += 1) {
      final next = (currentIndex + offset) % _reels.length;
      if (!_hiddenReels.contains(next)) {
        return next;
      }
    }
    return null;
  }

  Future<void> _copyReelLink(_ReelItem reel) async {
    await Clipboard.setData(
      ClipboardData(
        text: 'https://sumi.app/reels/${reel.creator}/${_currentIndex + 1}',
      ),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الريل')));
  }

  @override
  Widget build(BuildContext context) {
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
              onDoubleTap: _triggerReactionOverlay,
              onTap: _togglePlayback,
              child: PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: _reels.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                  _loadVideo(index);
                },
                itemBuilder: (context, index) {
                  final reel = _reels[index];
                  if (_hiddenReels.contains(index)) {
                    return const SizedBox.expand(
                      child: ColoredBox(color: Colors.black),
                    );
                  }
                  return _ReelPage(
                    reel: reel,
                    isCurrent: index == _currentIndex,
                    controller: index == _currentIndex
                        ? _videoController
                        : null,
                    progress: index == _currentIndex
                        ? _progress
                        : reel.progress,
                    timeLabel: index == _currentIndex
                        ? '${_formatDuration(_position)} / ${_formatDuration(_duration)}'
                        : reel.time,
                    liked: _likedReels.contains(index),
                    onClose: _handleClose,
                    onMorePressed: _showMoreSheet,
                    onLikePressed: _triggerReactionOverlay,
                    onCommentsPressed: () => _showCommentsSheet(reel),
                    onSharePressed: () => _copyReelLink(reel),
                    onProfileTap: () async {
                      final navigator = Navigator.of(this.context);
                      await _videoController?.pause();
                      if (!mounted) {
                        return;
                      }
                      await navigator.pushNamed(
                        reel.profileRouteName,
                        arguments: communityArgumentsForIdentity(
                          routeName: reel.profileRouteName,
                          title: reel.creator,
                          avatarPath: reel.avatarPath,
                          subtitle: reel.specialty,
                        ),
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
              ignoring: !_showReactionOverlay,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: _showReactionOverlay ? 1 : 0,
                child: Container(
                  color: AppColors.title.withValues(alpha: 0.45),
                  alignment: Alignment.center,
                  child: Icon(
                    liked ? Icons.favorite_rounded : Icons.favorite_rounded,
                    color: Colors.white,
                    size: 164,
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

class _ReelPage extends StatelessWidget {
  const _ReelPage({
    required this.reel,
    required this.isCurrent,
    required this.controller,
    required this.progress,
    required this.timeLabel,
    required this.liked,
    required this.onClose,
    required this.onMorePressed,
    required this.onLikePressed,
    required this.onCommentsPressed,
    required this.onSharePressed,
    required this.onProfileTap,
  });

  final _ReelItem reel;
  final bool isCurrent;
  final VideoPlayerController? controller;
  final double progress;
  final String timeLabel;
  final bool liked;
  final Future<void> Function() onClose;
  final Future<void> Function() onMorePressed;
  final VoidCallback onLikePressed;
  final VoidCallback onCommentsPressed;
  final VoidCallback onSharePressed;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (controller?.value.isInitialized ?? false)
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
                Colors.black.withValues(alpha: 0.08),
                Colors.black.withValues(alpha: 0.78),
              ],
              stops: const [0, 0.44, 1],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Stack(
            children: [
              if (!(controller?.value.isInitialized ?? false) && isCurrent)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              Positioned(
                left: 24,
                right: 24,
                top: 24,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _OverlayIconButton(
                      onTap: onClose,
                      width: 50,
                      height: 50,
                      icon: Icons.close_rounded,
                      background: const Color(0xFF939FA6),
                      iconSize: 18,
                    ),
                    _OverlayIconButton(
                      onTap: onMorePressed,
                      width: 41,
                      height: 27,
                      icon: Icons.more_horiz_rounded,
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 24,
                bottom: 214,
                child: Column(
                  children: [
                    _ActionCounterButton(
                      icon: liked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      value: reel.likes,
                      onTap: onLikePressed,
                    ),
                    const SizedBox(height: 18),
                    _ActionCounterButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      value: reel.commentsCount,
                      onTap: onCommentsPressed,
                    ),
                    const SizedBox(height: 18),
                    _ActionCounterButton(
                      icon: Icons.share_outlined,
                      value: reel.shares,
                      onTap: onSharePressed,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 36,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                reel.rating,
                                style: textTheme.bodyMedium?.copyWith(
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
                                              'متابع',
                                              style: textTheme.bodyMedium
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
                                              reel.creator,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.right,
                                              style: textTheme.bodyMedium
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
                                        reel.specialty,
                                        textAlign: TextAlign.right,
                                        style: textTheme.bodyMedium?.copyWith(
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
                                      image: AssetImage(reel.avatarPath),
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
                      reel.description,
                      textAlign: TextAlign.right,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      reel.views,
                      textAlign: TextAlign.right,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      timeLabel,
                      textAlign: TextAlign.right,
                      style: textTheme.bodyMedium?.copyWith(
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

class _OverlayIconButton extends StatelessWidget {
  const _OverlayIconButton({
    required this.onTap,
    required this.width,
    required this.height,
    required this.icon,
    this.background = const Color(0xA4939FA6),
    this.iconSize = 24,
  });

  final Future<void> Function() onTap;
  final double width;
  final double height;
  final IconData icon;
  final Color background;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(123),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(123),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: iconSize),
      ),
    );
  }
}

class _ActionCounterButton extends StatelessWidget {
  const _ActionCounterButton({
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
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.26),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: Colors.white, size: 25),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            shadows: const [
              Shadow(
                color: Color(0x4D000000),
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({required this.reel});

  final _ReelItem reel;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  late final TextEditingController _controller;
  late final List<_CommentItem> _comments;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _comments = List<_CommentItem>.from(widget.reel.comments);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendComment() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _comments.insert(
        0,
        _CommentItem(
          author: 'أنت',
          date: 'الآن',
          body: text,
          likes: '0',
          dislikes: '0',
          profileRouteName: widget.reel.profileRouteName,
          liked: false,
          disliked: false,
        ),
      );
      _controller.clear();
    });
  }

  void _insertEmoji(String emoji) {
    final selection = _controller.selection;
    final text = _controller.text;
    final start = selection.start < 0 ? text.length : selection.start;
    final end = selection.end < 0 ? text.length : selection.end;
    final nextText = text.replaceRange(start, end, '$emoji ');
    _controller.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + emoji.length + 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasComments = _comments.isNotEmpty;
    final maxHeight =
        MediaQuery.of(context).size.height * (hasComments ? 0.72 : 0.58);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 42),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            constraints: BoxConstraints(maxHeight: maxHeight),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.placeholder,
                        ),
                      ),
                      const Spacer(),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'التعليقات  ',
                              style: textTheme.bodyLarge?.copyWith(
                                color: AppColors.title,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text: '(${_comments.length})',
                              style: textTheme.bodyLarge?.copyWith(
                                color: AppColors.textSoft,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: hasComments
                      ? ListView.separated(
                          padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                          itemCount: _comments.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 18),
                          itemBuilder: (context, index) {
                            return _CommentCard(
                              item: _comments[index],
                              onProfileTap:
                                  _comments[index].profileRouteName == null
                                  ? null
                                  : () => Navigator.of(context).pushNamed(
                                      _comments[index].profileRouteName!,
                                      arguments: communityArgumentsForIdentity(
                                        routeName:
                                            _comments[index].profileRouteName!,
                                        title: _comments[index].author,
                                        avatarPath:
                                            'assets/images/home/avatar.png',
                                      ),
                                    ),
                            );
                          },
                        )
                      : Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 104,
                                  color: Colors.grey.withValues(alpha: 0.15),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'كن أول من يترك تعليقه على البوكس وشاركنا تجربتك!',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFFD8D8D8),
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: _sendComment,
                        borderRadius: BorderRadius.circular(100),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          textAlign: TextAlign.right,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendComment(),
                          decoration: InputDecoration(
                            hintText: 'اكتب تعليقك هنا..',
                            hintStyle: textTheme.bodyMedium?.copyWith(
                              color: AppColors.disabled,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFFAFAFA),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                              ),
                            ),
                            prefixIcon: IconButton(
                              onPressed: () => _insertEmoji('😊'),
                              icon: const Icon(
                                Icons.sentiment_satisfied_alt_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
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
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({required this.item, this.onProfileTap});

  final _CommentItem item;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              item.date,
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFBFBFBF),
                fontSize: 10,
              ),
            ),
            const Spacer(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onProfileTap,
                  child: Text(
                    item.author,
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF353A62),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onProfileTap,
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundImage: AssetImage(
                      'assets/images/home/avatar.png',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          item.body,
          textAlign: TextAlign.right,
          style: textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF808080),
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.59,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _CommentReaction(
              label: 'لم يعجبني',
              count: item.dislikes,
              icon: Icons.thumb_down_alt_rounded,
              color: item.disliked
                  ? const Color(0xFFF75555)
                  : const Color(0xFFC7C7C7),
            ),
            Container(
              width: 1,
              height: 20,
              margin: const EdgeInsets.symmetric(horizontal: 29),
              color: const Color(0xFFF4F4F4),
            ),
            _CommentReaction(
              label: 'اعجبني',
              count: item.likes,
              icon: Icons.thumb_up_alt_rounded,
              color: item.liked
                  ? const Color(0xFF12D18E)
                  : const Color(0xFFC7C7C7),
            ),
          ],
        ),
      ],
    );
  }
}

class _CommentReaction extends StatelessWidget {
  const _CommentReaction({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final String count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          count,
          style: textTheme.bodyMedium?.copyWith(
            color: const Color(0xFFC7C7C7),
            fontSize: 8,
          ),
        ),
      ],
    );
  }
}

class _MoreSheetTile extends StatelessWidget {
  const _MoreSheetTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.title,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReelItem {
  const _ReelItem({
    required this.imagePath,
    required this.videoUrl,
    required this.avatarPath,
    required this.creator,
    required this.profileRouteName,
    required this.specialty,
    required this.description,
    required this.views,
    required this.time,
    required this.rating,
    required this.likes,
    required this.commentsCount,
    required this.shares,
    required this.progress,
    required this.comments,
  });

  final String imagePath;
  final String videoUrl;
  final String avatarPath;
  final String creator;
  final String profileRouteName;
  final String specialty;
  final String description;
  final String views;
  final String time;
  final String rating;
  final String likes;
  final String commentsCount;
  final String shares;
  final double progress;
  final List<_CommentItem> comments;
}

class _CommentItem {
  const _CommentItem({
    required this.author,
    required this.date,
    required this.body,
    required this.likes,
    required this.dislikes,
    this.profileRouteName,
    required this.liked,
    required this.disliked,
  });

  final String author;
  final String date;
  final String body;
  final String likes;
  final String dislikes;
  final String? profileRouteName;
  final bool liked;
  final bool disliked;
}
