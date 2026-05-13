import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';

class CommunityCreatorVideoScreen extends StatefulWidget {
  const CommunityCreatorVideoScreen({
    super.key,
    this.profile = communityCreatorProfile,
    this.playlist,
    this.initialIndex = 0,
  });

  final CommunityCreatorProfile profile;
  final List<CommunityVideoEntry>? playlist;
  final int initialIndex;

  @override
  State<CommunityCreatorVideoScreen> createState() =>
      _CommunityCreatorVideoScreenState();
}

class _CommunityCreatorVideoScreenState
    extends State<CommunityCreatorVideoScreen> {
  VideoPlayerController? _controller;
  late final TextEditingController _commentController;
  late final List<_CreatorVideoComment> _comments;
  late int _currentIndex;
  bool _showControls = true;
  double _playbackSpeed = 1.0;

  bool get _usesGenericPlaylist =>
      widget.playlist != null && widget.playlist!.isNotEmpty;

  int get _itemsCount => _usesGenericPlaylist
      ? widget.playlist!.length
      : widget.profile.videos.length;

  String get _currentTitle => _usesGenericPlaylist
      ? widget.playlist![_currentIndex].title
      : widget.profile.videos[_currentIndex].title;

  String get _currentImagePath => _usesGenericPlaylist
      ? widget.playlist![_currentIndex].imagePath
      : widget.profile.videos[_currentIndex].imagePath;

  String get _currentViews => _usesGenericPlaylist
      ? widget.playlist![_currentIndex].views
      : widget.profile.videos[_currentIndex].views;

  String get _currentTimeAgo => _usesGenericPlaylist
      ? widget.playlist![_currentIndex].timeAgo
      : widget.profile.videos[_currentIndex].timeAgo;

  String get _currentCreatorName => _usesGenericPlaylist
      ? widget.playlist![_currentIndex].creatorName
      : widget.profile.name;

  String get _currentCreatorRole => _usesGenericPlaylist
      ? widget.playlist![_currentIndex].creatorRole
      : widget.profile.role;

  String get _currentCreatorAvatarPath => _usesGenericPlaylist
      ? widget.playlist![_currentIndex].creatorAvatarPath
      : widget.profile.avatarPath;

  String get _currentCreatorRouteName => _usesGenericPlaylist
      ? widget.playlist![_currentIndex].creatorRouteName
      : AppRoutes.communityCreator;

  Object? get _currentCreatorArguments => _usesGenericPlaylist
      ? communityArgumentsForIdentity(
          routeName: _currentCreatorRouteName,
          title: _currentCreatorName,
          avatarPath: _currentCreatorAvatarPath,
          subtitle: _currentCreatorRole,
        )
      : widget.profile;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController();
    _comments = <_CreatorVideoComment>[
      const _CreatorVideoComment(
        author: 'ريم عبدالله',
        date: 'منذ ساعتين',
        body: 'الفيديو واضح جدًا ومفيد، خصوصًا ترتيب الخطوات والمنتجات.',
      ),
      const _CreatorVideoComment(
        author: 'سارة ياسر',
        date: 'منذ يوم',
        body: 'أحببت طريقة الشرح المختصرة، ياريت جزء ثاني عن نفس الموضوع.',
      ),
    ];
    _currentIndex = widget.initialIndex.clamp(0, _itemsCount - 1);
    _enterVideoMode();
    _loadVideo(_currentIndex);
  }

  Future<void> _enterVideoMode() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreOrientation() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    _commentController.dispose();
    _controller?.removeListener(_handleVideoTick);
    _controller?.dispose();
    _restoreOrientation();
    super.dispose();
  }

  Future<void> _loadVideo(int index) async {
    final previous = _controller;
    _controller = null;
    setState(() {});

    previous?.removeListener(_handleVideoTick);
    await previous?.dispose();

    final source = _usesGenericPlaylist
        ? widget.playlist![index].videoUrl
        : widget.profile.videos[index].videoUrl;
    final controller = source.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(source))
        : VideoPlayerController.asset(source);

    _controller = controller;

    try {
      await controller.initialize();
      await controller.setLooping(false);
      await controller.setPlaybackSpeed(_playbackSpeed);
      await controller.play();
      controller.addListener(_handleVideoTick);
    } catch (_) {}

    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _handleVideoTick() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _changeVideo(int delta) async {
    final next = _currentIndex + delta;
    if (next < 0 || next >= _itemsCount) {
      return;
    }
    setState(() => _currentIndex = next);
    await _loadVideo(next);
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

  Future<void> _seekBy(int seconds) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    final target = controller.value.position + Duration(seconds: seconds);
    final bounded = target < Duration.zero
        ? Duration.zero
        : target > controller.value.duration
        ? controller.value.duration
        : target;
    await controller.seekTo(bounded);
  }

  Future<void> _showPlaybackSpeedSheet() async {
    final selectedSpeed = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        const speeds = <double>[0.75, 1.0, 1.25, 1.5, 2.0];
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'سرعة التشغيل',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                ...speeds.map(
                  (speed) => ListTile(
                    onTap: () => Navigator.of(context).pop(speed),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      '${speed.toStringAsFixed(speed.truncateToDouble() == speed ? 0 : 2)}x',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: speed == _playbackSpeed
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedSpeed == null) {
      return;
    }

    _playbackSpeed = selectedSpeed;
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      await controller.setPlaybackSpeed(selectedSpeed);
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _copyCurrentVideoLink() async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(
        text: _usesGenericPlaylist
            ? 'https://sumi.app/community/video/$_currentCreatorName/$_currentTitle'
            : 'https://sumi.app/community/creator/${widget.profile.name}/$_currentTitle',
      ),
    );
    if (!mounted) {
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('تم نسخ رابط الفيديو')),
    );
  }

  Future<void> _openCreatorProfile() async {
    final controller = _controller;
    final wasPlaying = controller?.value.isPlaying ?? false;
    await controller?.pause();
    await _restoreOrientation();
    if (!mounted) {
      return;
    }
    await Navigator.of(
      context,
    ).pushNamed(_currentCreatorRouteName, arguments: _currentCreatorArguments);
    if (!mounted) {
      return;
    }
    await _enterVideoMode();
    if (wasPlaying && controller != null && controller.value.isInitialized) {
      await controller.play();
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openCommentsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        return SafeArea(
          top: false,
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.72,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'التعليقات',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _comments.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final comment = _comments[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FB),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                comment.author,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.title,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                comment.date,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                comment.body,
                                textAlign: TextAlign.right,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.title,
                                      fontSize: 13,
                                    ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      FilledButton(
                        onPressed: () {
                          final text = _commentController.text.trim();
                          if (text.isEmpty) {
                            return;
                          }
                          setState(() {
                            _comments.insert(
                              0,
                              _CreatorVideoComment(
                                author: 'أنت',
                                date: 'الآن',
                                body: text,
                              ),
                            );
                            _commentController.clear();
                          });
                          Navigator.of(sheetContext).pop();
                        },
                        child: const Text('إرسال'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          textAlign: TextAlign.right,
                          decoration: InputDecoration(
                            hintText: 'اكتب تعليقك هنا',
                            filled: true,
                            fillColor: const Color(0xFFF8F9FB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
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
        );
      },
    );
  }

  String _formatDuration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final isReady = controller?.value.isInitialized ?? false;
    final duration = controller?.value.duration ?? Duration.zero;
    final position = controller?.value.position ?? Duration.zero;
    final progress = duration.inMilliseconds == 0
        ? 0.0
        : position.inMilliseconds / duration.inMilliseconds;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => setState(() => _showControls = !_showControls),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: isReady
                    ? FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: controller!.value.size.width,
                          height: controller.value.size.height,
                          child: VideoPlayer(controller),
                        ),
                      )
                    : Image.asset(_currentImagePath, fit: BoxFit.contain),
              ),
              if (!isReady)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _showControls ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !_showControls,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.58),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.78),
                        ],
                        stops: const [0, 0.42, 1],
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _showControls ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !_showControls,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _PlayerActionBubble(
                              icon: Icons.more_horiz_rounded,
                              onTap: _showPlaybackSpeedSheet,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _currentTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            _PlayerActionBubble(
                              icon: Icons.arrow_forward_rounded,
                              onTap: () => Navigator.of(context).maybePop(),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _PlayerControlButton(
                              icon: Icons.skip_next_rounded,
                              onTap: () => _changeVideo(1),
                            ),
                            const SizedBox(width: 18),
                            _PlayerControlButton(
                              icon: Icons.forward_10_rounded,
                              onTap: () => _seekBy(10),
                            ),
                            const SizedBox(width: 18),
                            _PlayerControlButton(
                              icon: controller?.value.isPlaying ?? false
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 72,
                              onTap: _togglePlayback,
                            ),
                            const SizedBox(width: 18),
                            _PlayerControlButton(
                              icon: Icons.replay_10_rounded,
                              onTap: () => _seekBy(-10),
                            ),
                            const SizedBox(width: 18),
                            _PlayerControlButton(
                              icon: Icons.skip_previous_rounded,
                              onTap: () => _changeVideo(-1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            _PlayerActionBubble(
                              icon: Icons.settings_outlined,
                              onTap: _showPlaybackSpeedSheet,
                            ),
                            const SizedBox(width: 10),
                            _PlayerActionBubble(
                              icon: Icons.chat_bubble_outline_rounded,
                              onTap: _openCommentsSheet,
                            ),
                            const SizedBox(width: 10),
                            _PlayerActionBubble(
                              icon: Icons.share_outlined,
                              onTap: _copyCurrentVideoLink,
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: _openCreatorProfile,
                              borderRadius: BorderRadius.circular(999),
                              child: Row(
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _currentCreatorName,
                                        textAlign: TextAlign.right,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _currentCreatorRole,
                                        textAlign: TextAlign.right,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Colors.white.withValues(
                                                alpha: 0.76,
                                              ),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 10),
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundImage: AssetImage(
                                      _currentCreatorAvatarPath,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            '$_currentViews • $_currentTimeAgo',
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.84),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: LinearProgressIndicator(
                            minHeight: 4,
                            value: progress.clamp(0.0, 1.0),
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.22,
                            ),
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              _formatDuration(position),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const Spacer(),
                            Text(
                              _formatDuration(duration),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 11,
                                  ),
                            ),
                          ],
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

class _PlayerControlButton extends StatelessWidget {
  const _PlayerControlButton({
    required this.icon,
    required this.onTap,
    this.size = 52,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: size * 0.46),
      ),
    );
  }
}

class _PlayerActionBubble extends StatelessWidget {
  const _PlayerActionBubble({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _CreatorVideoComment {
  const _CreatorVideoComment({
    required this.author,
    required this.date,
    required this.body,
  });

  final String author;
  final String date;
  final String body;
}
