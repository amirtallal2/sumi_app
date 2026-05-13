import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';

class CommunityVideoDetailsScreen extends StatefulWidget {
  const CommunityVideoDetailsScreen({
    super.key,
    this.entry = communityPrimaryVideo,
  });

  final CommunityVideoEntry entry;

  @override
  State<CommunityVideoDetailsScreen> createState() =>
      _CommunityVideoDetailsScreenState();
}

class _CommunityVideoDetailsScreenState
    extends State<CommunityVideoDetailsScreen> {
  VideoPlayerController? _controller;
  late final TextEditingController _commentController;
  late final List<_VideoComment> _comments;
  late bool _isFollowingCreator;
  final Set<String> _hiddenRelatedTitles = <String>{};
  bool _expanded = false;
  bool _isSaved = false;
  bool _isLiked = false;

  Object? get _creatorRouteArguments {
    if (widget.entry.creatorRouteName == AppRoutes.communityCreator) {
      return communityCreatorProfile;
    }
    return communityProfile;
  }

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _comments = <_VideoComment>[
      const _VideoComment(
        author: 'طارق سليمان',
        date: '25/5/2023',
        avatarPath: CommunityBuilderAssets.commentAvatar1,
        body:
            'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد النص..',
        likes: '1400',
        dislikes: '260',
        isDisliked: true,
      ),
      const _VideoComment(
        author: 'ياسر ايوب',
        date: '25/5/2023',
        avatarPath: CommunityBuilderAssets.replyAvatar1,
        body:
            'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد النص..',
        likes: '1400',
        dislikes: '260',
        isLiked: true,
      ),
    ];
    _isFollowingCreator = widget.entry.isFollowingCreator;
    _loadVideo();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadVideo() async {
    final source = widget.entry.videoUrl;
    final controller = source.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(source))
        : VideoPlayerController.asset(source);
    _controller = controller;

    try {
      await controller.initialize();
    } catch (_) {}

    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
    setState(() {});
  }

  Future<void> _openCommentsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _VideoCommentsSheet(
          comments: _comments,
          controller: _commentController,
          onSend: _sendComment,
          onClose: () => Navigator.of(sheetContext).pop(),
          onInsertEmoji: _insertCommentEmoji,
          creatorRouteName: widget.entry.creatorRouteName,
          creatorRouteArguments: _creatorRouteArguments,
        );
      },
    );
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _comments.insert(
        0,
        _VideoComment(
          author: 'أنت',
          date: 'الآن',
          body: text,
          avatarPath: widget.entry.creatorAvatarPath,
          likes: '0',
          dislikes: '0',
          routeName: AppRoutes.communityProfile,
        ),
      );
      _commentController.clear();
    });
  }

  void _insertCommentEmoji(String emoji) {
    final selection = _commentController.selection;
    final text = _commentController.text;
    final start = selection.start < 0 ? text.length : selection.start;
    final end = selection.end < 0 ? text.length : selection.end;
    final nextText = text.replaceRange(start, end, '$emoji ');
    _commentController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + emoji.length + 1),
    );
  }

  Future<void> _openShareSheet() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) =>
          _VideoShareSheet(onClose: () => Navigator.of(sheetContext).pop()),
    );
    if (!mounted || action == null) {
      return;
    }
    if (action == 'نسخ الرابط') {
      await Clipboard.setData(
        ClipboardData(
          text:
              'https://sumi.app/video/${widget.entry.creatorName}/${widget.entry.title}',
        ),
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الفيديو')));
      return;
    }
    if (action == 'اخفاء الفيديو') {
      setState(() => _hiddenRelatedTitles.add(widget.entry.title));
      if (_hiddenRelatedTitles.containsAll(
        communityVideoEntries.map((entry) => entry.title),
      )) {
        Navigator.of(context).maybePop();
      }
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم فتح مشاركة الفيديو')));
  }

  Future<void> _openMoreSheet() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _VideoActionSheet(
        title: 'خيارات الفيديو',
        actions: const [
          _SheetAction(label: 'مشاركة', icon: Icons.share_outlined),
          _SheetAction(
            label: 'اخفاء الفيديو',
            icon: Icons.visibility_off_outlined,
          ),
          _SheetAction(label: 'ابلاغ', icon: Icons.flag_outlined),
        ],
      ),
    );
    if (!mounted || action == null) {
      return;
    }
    if (action == 'اخفاء الفيديو') {
      setState(() => _hiddenRelatedTitles.add(widget.entry.title));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم إخفاء الفيديو')));
      return;
    }
    if (action == 'ابلاغ') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم إرسال البلاغ')));
      return;
    }
    await _openShareSheet();
  }

  Future<void> _openFullscreenPlayer() async {
    final playlist = <CommunityVideoEntry>[
      widget.entry,
      ...communityVideoEntries.where(
        (video) =>
            video.title != widget.entry.title ||
            video.creatorName != widget.entry.creatorName,
      ),
    ];
    await Navigator.of(context).pushNamed(
      AppRoutes.communityCreatorVideo,
      arguments: CommunityCreatorVideoArgs(playlist: playlist),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final controller = _controller;
    final isReady = controller?.value.isInitialized ?? false;
    final currentPosition = _formatVideoClock(
      controller?.value.position ?? Duration.zero,
    );
    final totalDuration = _formatVideoClock(
      controller?.value.duration ?? _parseDurationLabel(entry.duration),
    );
    final durationMillis =
        controller?.value.duration.inMilliseconds ??
        _parseDurationLabel(entry.duration).inMilliseconds;
    final progressValue = durationMillis <= 0
        ? 0.0
        : (controller?.value.position.inMilliseconds ?? 0) / durationMillis;
    final relatedVideos = communityVideoEntries
        .where(
          (video) =>
              (video.title != entry.title ||
                  video.creatorName != entry.creatorName) &&
              !_hiddenRelatedTitles.contains(video.title),
        )
        .take(3)
        .toList(growable: false);
    final description = _expanded || entry.description.length <= 110
        ? entry.description
        : '${entry.description.substring(0, 110)}...';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _VideoHeroSection(
              imagePath: entry.imagePath,
              controller: controller,
              isReady: isReady,
              isPlaying: controller?.value.isPlaying ?? false,
              currentPosition: currentPosition,
              totalDuration: totalDuration,
              progressValue: progressValue,
              onBackTap: () => Navigator.of(context).maybePop(),
              onMoreTap: _openMoreSheet,
              onFullscreenTap: _openFullscreenPlayer,
              onPlayPauseTap: _togglePlayback,
            ),
            Transform.translate(
              offset: const Offset(0, -18),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '7.6 مليون مشاهدة',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF637D92),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '•',
                            style: TextStyle(color: Color(0xFF637D92)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            entry.timeAgo,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF637D92),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '•',
                            style: TextStyle(color: Color(0xFF637D92)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            entry.category,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF637D92),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.title,
                            size: 22,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        entry.title,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.title,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => setState(() => _expanded = !_expanded),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: description),
                              TextSpan(
                                text: _expanded ? ' عرض أقل' : ' عرض المزيد',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: const Color(0xFF637D92),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.65,
                              ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _VideoActionMetric(
                              icon: _isLiked
                                  ? Icons.thumb_up_rounded
                                  : Icons.thumb_up_outlined,
                              label: '20 ألف إعجاب',
                              onTap: () => setState(() => _isLiked = !_isLiked),
                            ),
                          ),
                          Expanded(
                            child: _VideoActionMetric(
                              icon: _isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              label: 'حفظ',
                              onTap: () => setState(() => _isSaved = !_isSaved),
                            ),
                          ),
                          Expanded(
                            child: _VideoActionMetric(
                              icon: Icons.chat_bubble_outline_rounded,
                              label: 'إضافة تعليق',
                              onTap: _openCommentsSheet,
                            ),
                          ),
                          Expanded(
                            child: _VideoActionMetric(
                              icon: Icons.reply_rounded,
                              label: 'مشاركة',
                              onTap: _openShareSheet,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFFF0F0F0)),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          InkWell(
                            onTap: () => setState(
                              () => _isFollowingCreator = !_isFollowingCreator,
                            ),
                            borderRadius: BorderRadius.circular(100),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _isFollowingCreator
                                    ? AppColors.primary
                                    : AppColors.primarySurface,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Text(
                                _isFollowingCreator
                                    ? 'الغاء المتابعة'
                                    : 'متابعة',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: _isFollowingCreator
                                          ? Colors.white
                                          : AppColors.primary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: () => Navigator.of(context).pushNamed(
                                entry.creatorRouteName,
                                arguments: _creatorRouteArguments,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.creatorName,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                color: const Color(0xFF212121),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          entry.creatorRole,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: const Color(0xFF707070),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(28),
                                    child: Image.asset(
                                      entry.creatorAvatarPath,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const _VideoPromoBanner(),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          TextButton(
                            onPressed: _openCommentsSheet,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                            ),
                            child: Text(
                              'عرض الكل',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'محتوى جديد لك',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: const Color(0xFF212121),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: _openCommentsSheet,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFAFA),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFF0F0F0)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundImage: AssetImage(
                                  entry.creatorAvatarPath,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  'اكتب تعليقك هنا..',
                                  textAlign: TextAlign.right,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: const Color(0xFF9E9E9E),
                                        fontSize: 14,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      ...relatedVideos.map(
                        (video) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _RelatedVideoCard(
                            entry: video,
                            onHide: () => setState(
                              () => _hiddenRelatedTitles.add(video.title),
                            ),
                            onShare: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              await Clipboard.setData(
                                ClipboardData(
                                  text:
                                      'https://sumi.app/video/${video.creatorName}/${video.title}',
                                ),
                              );
                              if (!mounted) {
                                return;
                              }
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text('تم نسخ رابط الفيديو'),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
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

class _VideoActionMetric extends StatelessWidget {
  const _VideoActionMetric({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFAAB9C5), size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFFAAB9C5),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RelatedVideoCard extends StatelessWidget {
  const _RelatedVideoCard({
    required this.entry,
    required this.onHide,
    required this.onShare,
  });

  final CommunityVideoEntry entry;
  final VoidCallback onHide;
  final VoidCallback onShare;

  void _openCreator(BuildContext context) {
    final arguments = communityArgumentsForIdentity(
      routeName: entry.creatorRouteName,
      title: entry.creatorName,
      avatarPath: entry.creatorAvatarPath,
      subtitle: entry.creatorRole,
    );
    Navigator.of(
      context,
    ).pushNamed(entry.creatorRouteName, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.communityVideoDetails,
        arguments: CommunityVideoDetailsArgs(entry: entry),
      ),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                SizedBox(
                  width: 160,
                  height: 90,
                  child: Image.asset(entry.imagePath, fit: BoxFit.cover),
                ),
                const Positioned.fill(
                  child: Center(
                    child: Icon(
                      Icons.play_circle_fill_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC181A20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      entry.duration,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF212121),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _openCreator(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Text(
                    '${entry.creatorName} • ${entry.views} • ${entry.timeAgo}',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF424242),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () => _openCreator(context),
            borderRadius: BorderRadius.circular(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                entry.creatorAvatarPath,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () async {
              final action = await showModalBottomSheet<String>(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (_) => const _VideoActionSheet(
                  title: 'خيارات الفيديو',
                  actions: [
                    _SheetAction(label: 'مشاركة', icon: Icons.share_outlined),
                    _SheetAction(
                      label: 'اخفاء الفيديو',
                      icon: Icons.visibility_off_outlined,
                    ),
                  ],
                ),
              );
              if (action == 'اخفاء الفيديو') {
                onHide();
                return;
              }
              if (action == 'مشاركة') {
                onShare();
              }
            },
            child: const Icon(
              Icons.more_horiz_rounded,
              color: AppColors.placeholder,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoHeroSection extends StatelessWidget {
  const _VideoHeroSection({
    required this.imagePath,
    required this.controller,
    required this.isReady,
    required this.isPlaying,
    required this.currentPosition,
    required this.totalDuration,
    required this.progressValue,
    required this.onBackTap,
    required this.onMoreTap,
    required this.onFullscreenTap,
    required this.onPlayPauseTap,
  });

  final String imagePath;
  final VideoPlayerController? controller;
  final bool isReady;
  final bool isPlaying;
  final String currentPosition;
  final String totalDuration;
  final double progressValue;
  final VoidCallback onBackTap;
  final VoidCallback onMoreTap;
  final VoidCallback onFullscreenTap;
  final VoidCallback onPlayPauseTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 340,
      child: Stack(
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
            Image.asset(imagePath, fit: BoxFit.cover),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.18),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.42),
                  ],
                ),
              ),
            ),
          ),
          if (!isReady)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 12,
            left: 24,
            child: _OverlayCircleButton(
              icon: Icons.more_horiz_rounded,
              onTap: onMoreTap,
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 12,
            right: 24,
            child: _OverlayCircleButton(
              icon: Icons.arrow_forward_rounded,
              onTap: onBackTap,
            ),
          ),
          Center(
            child: InkWell(
              onTap: onPlayPauseTap,
              borderRadius: BorderRadius.circular(100),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 38,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                minHeight: 5,
                value: progressValue.clamp(0, 1),
                backgroundColor: Colors.white.withValues(alpha: 0.38),
                color: AppColors.primary,
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 20,
            child: Row(
              children: [
                InkWell(
                  onTap: onFullscreenTap,
                  child: const Icon(
                    Icons.fullscreen_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const Spacer(),
                Text(
                  '$currentPosition / $totalDuration',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayCircleButton extends StatelessWidget {
  const _OverlayCircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _VideoPromoBanner extends StatelessWidget {
  const _VideoPromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFAD66F1), Color(0xFF7E3AE9)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إعلانات سومي الذكية',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'اكتشف محتوى ومنتجات مرتبطة بهذا الفيديو بضغطة واحدة.',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoShareSheet extends StatelessWidget {
  const _VideoShareSheet({required this.onClose});

  final VoidCallback onClose;

  static const _contacts = <({String name, String imagePath, IconData icon})>[
    (
      name: 'سيف سالم',
      imagePath: CommunityBuilderAssets.follower10,
      icon: Icons.chat_bubble_rounded,
    ),
    (
      name: 'يوسف خميس',
      imagePath: CommunityBuilderAssets.follower9,
      icon: Icons.public_rounded,
    ),
    (
      name: 'عمر الكيلاني',
      imagePath: CommunityBuilderAssets.follower8,
      icon: Icons.camera_alt_rounded,
    ),
    (
      name: 'محمود عبدالله',
      imagePath: CommunityBuilderAssets.follower7,
      icon: Icons.send_rounded,
    ),
  ];

  static const _platforms = <({String label, IconData icon, Color color})>[
    (label: 'نسخ الرابط', icon: Icons.copy_rounded, color: Color(0xFF8E47E5)),
    (label: 'فيسبوك', icon: Icons.public_rounded, color: Color(0xFF1877F2)),
    (
      label: 'إنستقرام',
      icon: Icons.camera_alt_rounded,
      color: Color(0xFFE4405F),
    ),
    (label: 'تلجرام', icon: Icons.send_rounded, color: Color(0xFF27A6E5)),
    (
      label: 'واتساب',
      icon: Icons.chat_bubble_rounded,
      color: Color(0xFF22C55E),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFECECEC),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  InkWell(
                    onTap: onClose,
                    child: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFFBDBDBD),
                      size: 24,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'مشاركة',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'الأصدقاء',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFBCC4CC),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 94,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  reverse: false,
                  itemCount: _contacts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 18),
                  itemBuilder: (context, index) {
                    final contact = _contacts[index];
                    return SizedBox(
                      width: 74,
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundImage: AssetImage(contact.imagePath),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    contact.icon,
                                    color: const Color(0xFF22C55E),
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            contact.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.title,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'وسائل التواصل الاجتماعي',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFBCC4CC),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 102,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  reverse: false,
                  itemCount: _platforms.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 18),
                  itemBuilder: (context, index) {
                    final platform = _platforms[index];
                    return InkWell(
                      onTap: () => Navigator.of(context).pop(platform.label),
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 76,
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: platform.color,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                platform.icon,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              platform.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.title,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }
}

class _VideoCommentsSheet extends StatelessWidget {
  const _VideoCommentsSheet({
    required this.comments,
    required this.controller,
    required this.onSend,
    required this.onClose,
    required this.onInsertEmoji,
    required this.creatorRouteName,
    required this.creatorRouteArguments,
  });

  final List<_VideoComment> comments;
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onClose;
  final ValueChanged<String> onInsertEmoji;
  final String creatorRouteName;
  final Object? creatorRouteArguments;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 28),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      InkWell(
                        onTap: onClose,
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFBDBDBD),
                          size: 24,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'التعليقات (${comments.length})',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.title,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: comments.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              'كن أول من يترك تعليقه على البوكس وشاركنا تجربتك!',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: const Color(0xFFD8D8D8),
                                    fontSize: 10,
                                  ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            itemCount: comments.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 18),
                            itemBuilder: (context, index) {
                              final comment = comments[index];
                              final canOpenProfile = comment.routeName != null;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  comment.date,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: const Color(
                                                          0xFFBFBFBF,
                                                        ),
                                                        fontSize: 10,
                                                      ),
                                                ),
                                                const Spacer(),
                                                InkWell(
                                                  onTap: canOpenProfile
                                                      ? () => Navigator.of(context).pushNamed(
                                                          comment.routeName!,
                                                          arguments:
                                                              comment.routeName ==
                                                                  creatorRouteName
                                                              ? creatorRouteArguments
                                                              : communityArgumentsForIdentity(
                                                                  routeName: comment
                                                                      .routeName!,
                                                                  title: comment
                                                                      .author,
                                                                  avatarPath:
                                                                      comment
                                                                          .avatarPath,
                                                                ),
                                                        )
                                                      : null,
                                                  child: Text(
                                                    comment.author,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          color: const Color(
                                                            0xFF353A62,
                                                          ),
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              comment.body,
                                              textAlign: TextAlign.right,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: const Color(
                                                      0xFF808080,
                                                    ),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    height: 1.55,
                                                  ),
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: [
                                                Text(
                                                  comment.likes,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: const Color(
                                                          0xFFB0B0B0,
                                                        ),
                                                        fontSize: 11,
                                                      ),
                                                ),
                                                const SizedBox(width: 6),
                                                Icon(
                                                  Icons.thumb_up_alt_rounded,
                                                  size: 18,
                                                  color: comment.isLiked
                                                      ? const Color(0xFF16C47F)
                                                      : const Color(0xFFC8C8C8),
                                                ),
                                                const Spacer(),
                                                Text(
                                                  comment.dislikes,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: const Color(
                                                          0xFFB0B0B0,
                                                        ),
                                                        fontSize: 11,
                                                      ),
                                                ),
                                                const SizedBox(width: 6),
                                                Icon(
                                                  Icons.thumb_down_alt_rounded,
                                                  size: 18,
                                                  color: comment.isDisliked
                                                      ? const Color(0xFFF0445A)
                                                      : const Color(0xFFC8C8C8),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      InkWell(
                                        onTap: canOpenProfile
                                            ? () => Navigator.of(context).pushNamed(
                                                comment.routeName!,
                                                arguments:
                                                    comment.routeName ==
                                                        creatorRouteName
                                                    ? creatorRouteArguments
                                                    : communityArgumentsForIdentity(
                                                        routeName:
                                                            comment.routeName!,
                                                        title: comment.author,
                                                        avatarPath:
                                                            comment.avatarPath,
                                                      ),
                                              )
                                            : null,
                                        child: CircleAvatar(
                                          radius: 22,
                                          backgroundImage: AssetImage(
                                            comment.avatarPath,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  const Divider(
                                    height: 16,
                                    color: Color(0xFFF5F5F5),
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primary,
                        child: IconButton(
                          onPressed: onSend,
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          textAlign: TextAlign.right,
                          onSubmitted: (_) => onSend(),
                          decoration: InputDecoration(
                            hintText: 'اكتب رسالتك هنا..',
                            prefixIcon: IconButton(
                              onPressed: () => onInsertEmoji('😊'),
                              icon: const Icon(
                                Icons.emoji_emotions_outlined,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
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
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoActionSheet extends StatelessWidget {
  const _VideoActionSheet({required this.title, required this.actions});

  final String title;
  final List<_SheetAction> actions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 3,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEEEE),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.title,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 18),
              ...actions.map(
                (action) => Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(action.label),
                    borderRadius: BorderRadius.circular(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          action.label,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: const Color(0xFF4A5E6D),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          action.icon,
                          color: const Color(0xFF4A5E6D),
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetAction {
  const _SheetAction({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class _VideoComment {
  const _VideoComment({
    required this.author,
    required this.date,
    required this.body,
    required this.avatarPath,
    required this.likes,
    required this.dislikes,
    this.routeName,
    this.isLiked = false,
    this.isDisliked = false,
  });

  final String author;
  final String date;
  final String body;
  final String avatarPath;
  final String likes;
  final String dislikes;
  final String? routeName;
  final bool isLiked;
  final bool isDisliked;
}

String _formatVideoClock(Duration duration) {
  final totalSeconds = duration.inSeconds;
  final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

Duration _parseDurationLabel(String label) {
  final parts = label.split(':');
  if (parts.length != 2) {
    return Duration.zero;
  }
  final minutes = int.tryParse(parts[0]) ?? 0;
  final seconds = int.tryParse(parts[1]) ?? 0;
  return Duration(minutes: minutes, seconds: seconds);
}
