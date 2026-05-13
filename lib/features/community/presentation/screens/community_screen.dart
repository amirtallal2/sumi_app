import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../home/presentation/data/home_builder_assets.dart';
import '../data/community_data.dart';
import 'community_shared.dart';

const _communityHorizontalPadding = 12.0;

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  bool _showWelcome = true;
  late final List<CommunityPost> _feedPosts;

  @override
  void initState() {
    super.initState();
    _feedPosts = List<CommunityPost>.from(communityFeedPosts);
  }

  Future<void> _openComposerSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x731D2035),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: _CreatePostSheet(
          onPublish: (content) {
            if (!mounted) {
              return;
            }

            setState(() {
              _feedPosts.insert(
                0,
                CommunityPost(
                  author: 'شمس الأميره',
                  badge: '',
                  badgeStyle: CommunityBadgeStyle.outline,
                  timeAgo: 'الآن',
                  content: content,
                  avatarPath: CommunityBuilderAssets.headerAvatar,
                  likeSummary: '0 اعجبني',
                  commentsSummary: '0 تعليقات',
                ),
              );
            });
          },
        ),
      ),
    );
  }

  Future<void> _openPostActionsSheet(CommunityPost post) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x731D2035),
      builder: (sheetContext) => _PostActionsSheet(
        onCopyLink: () async {
          await Clipboard.setData(
            ClipboardData(
              text: 'https://sumi.app/community/posts/${post.author.hashCode}',
            ),
          );
          if (sheetContext.mounted) {
            Navigator.of(sheetContext).pop();
          }
          if (!mounted) {
            return;
          }
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط المنشور')));
        },
        onHide: () {
          setState(() {
            _feedPosts.remove(post);
          });
          Navigator.of(sheetContext).pop();
        },
        onReport: () {
          Navigator.of(sheetContext).pop();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('تم إرسال البلاغ')));
        },
      ),
    );
  }

  void _handleQuickActionTap(CommunityQuickAction action) {
    switch (action.title) {
      case 'المدونة':
        Navigator.of(context).pushNamed(AppRoutes.communityTips);
        break;
      case 'منشور':
        _openComposerSheet();
        break;
      case 'الوظائف':
        Navigator.of(context).pushNamed(AppRoutes.jobs);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const CommunityBottomNavigation(
        currentTab: CommunityNavTab.community,
      ),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const _CommunityHeader(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      _communityHorizontalPadding,
                      12,
                      _communityHorizontalPadding,
                      108,
                    ),
                    children: [
                      Text(
                        'أضافة منشور',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.title,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _ComposerCard(onTap: _openComposerSheet),
                      const SizedBox(height: 16),
                      _QuickActionsRow(onActionTap: _handleQuickActionTap),
                      const SizedBox(height: 16),
                      _FeaturedBlogCard(
                        onMoreTap: () =>
                            _openPostActionsSheet(communityFeedPosts.first),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'سومي يوفر مساحة حرة للمناقشة وتبادل المعلومات والأفكار',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF323F49),
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _PostsHeader(),
                      const SizedBox(height: 12),
                      ..._feedPosts.map(
                        (post) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: CommunityPostCard(
                            post: post,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.communityPostDetails,
                              arguments: CommunityPostDetailsArgs(post: post),
                            ),
                            onMoreTap: () => _openPostActionsSheet(post),
                            onHashTagTap: (_) =>
                                Navigator.of(context).pushNamed(
                                  AppRoutes.communityTopic,
                                  arguments: communityDefaultTopic,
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
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_showWelcome,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                opacity: _showWelcome ? 1 : 0,
                child: ColoredBox(
                  color: AppColors.title.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_showWelcome,
              child: SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    offset: _showWelcome ? Offset.zero : const Offset(0, 0.14),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 220),
                      opacity: _showWelcome ? 1 : 0,
                      child: _WelcomeSheet(
                        onClose: () => setState(() => _showWelcome = false),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunityHeader extends StatelessWidget {
  const _CommunityHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        _communityHorizontalPadding,
        14,
        _communityHorizontalPadding,
        0,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
            borderRadius: BorderRadius.circular(64),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                  child: Image.asset(
                    CommunityBuilderAssets.headerAvatar,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'شمس الأميره',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.39,
                      ),
                    ),
                    Text(
                      'جمالكِ يبدأ هنا!',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSoft,
                        fontSize: 9,
                        fontWeight: FontWeight.w400,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          _HeaderIconButton(
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
            child: const _TintedSvg(path: HomeBuilderSvgs.search),
          ),
          const SizedBox(width: 12),
          _HeaderIconButton(
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.notifications),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const _TintedSvg(path: HomeBuilderSvgs.bell),
                Positioned(
                  right: -3,
                  top: -2,
                  child: Container(
                    height: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accentRed,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Center(
                      child: Text(
                        '99',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          height: 1,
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
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(48),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(48),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _TintedSvg extends StatelessWidget {
  const _TintedSvg({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      path,
      width: 20,
      height: 20,
      colorFilter: const ColorFilter.mode(Color(0xFFC2CDD6), BlendMode.srcIn),
    );
  }
}

class _ComposerCard extends StatelessWidget {
  const _ComposerCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          const Divider(color: Color(0xFFF8F8F8), height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(45),
                  child: Image.asset(
                    CommunityBuilderAssets.composerAvatar,
                    width: 35,
                    height: 35,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'بما تفكري اليوم ؟',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFF8F8F8), height: 1),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({required this.onActionTap});

  final ValueChanged<CommunityQuickAction> onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: communityQuickActions
          .map(
            (action) => Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: action == communityQuickActions.last ? 0 : 6,
                ),
                child: _QuickActionButton(
                  action: action,
                  onTap: () => onActionTap(action),
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _FeaturedBlogCard extends StatelessWidget {
  const _FeaturedBlogCard({required this.onMoreTap});

  final VoidCallback onMoreTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.communityTips),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF8F8F8)),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      CommunityBuilderAssets.postAvatarSecondary,
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'ياسين الامير',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.title,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  height: 1,
                                ),
                          ),
                          const SizedBox(width: 4),
                          const _BadgeChip(
                            label: 'متابعة',
                            style: CommunityBadgeStyle.filled,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'اليوم  10:23م',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSoft,
                          fontSize: 8,
                          fontWeight: FontWeight.w400,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: onMoreTap,
                    borderRadius: BorderRadius.circular(12),
                    child: SvgPicture.asset(
                      HomeBuilderSvgs.menuDots,
                      width: 24,
                      height: 24,
                      colorFilter: const ColorFilter.mode(
                        AppColors.textSoft,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                communityTipsTitle,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.title,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                alignment: WrapAlignment.start,
                spacing: 13,
                runSpacing: 6,
                children: [
                  Text(
                    communityTipsTags.first,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF1AB385),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    communityTipsTags.last,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFF68801),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 380 / 280,
                    child: Image.asset(
                      CommunityBuilderAssets.tipsBackground,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            const Color(0xCC181A20).withValues(alpha: 0.15),
                            const Color(0xCC181A20),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 18,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              '07:48 / 12:35',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final knobOffset =
                                      (constraints.maxWidth * 0.59) - 6;
                                  return Stack(
                                    clipBehavior: Clip.none,
                                    alignment: AlignmentDirectional.centerEnd,
                                    children: [
                                      Container(
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.5,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            100,
                                          ),
                                        ),
                                      ),
                                      FractionallySizedBox(
                                        widthFactor: 0.59,
                                        child: Container(
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(
                                              100,
                                            ),
                                          ),
                                        ),
                                      ),
                                      PositionedDirectional(
                                        start: knobOffset.clamp(
                                          0,
                                          constraints.maxWidth - 12,
                                        ),
                                        child: Container(
                                          width: 12,
                                          height: 12,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: const [
                            Icon(
                              Icons.fullscreen_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            Spacer(),
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 16),
                            Icon(
                              Icons.share_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 16),
                            Icon(
                              Icons.settings_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({required this.action, required this.onTap});

  final CommunityQuickAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  action.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                SvgPicture.string(action.iconSvg, width: 22, height: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PostsHeader extends StatelessWidget {
  const _PostsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'المنشورات',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Container(
          width: 86,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'الاحدث',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CommunityPostCard extends StatefulWidget {
  const CommunityPostCard({
    super.key,
    required this.post,
    this.onTap,
    this.onMoreTap,
    this.onHashTagTap,
    this.onProfileTap,
  });

  final CommunityPost post;
  final VoidCallback? onTap;
  final VoidCallback? onMoreTap;
  final ValueChanged<String>? onHashTagTap;
  final VoidCallback? onProfileTap;

  @override
  State<CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<CommunityPostCard> {
  late bool _isLiked;
  late int _likesCount;

  CommunityPost get post => widget.post;

  @override
  void initState() {
    super.initState();
    _isLiked = post.isLiked;
    _likesCount = _extractLeadingNumber(post.likeSummary);
  }

  int _extractLeadingNumber(String label) {
    final match = RegExp(r'\d+').firstMatch(label);
    return int.tryParse(match?.group(0) ?? '0') ?? 0;
  }

  String get _likesLabel => '$_likesCount اعجبني';

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      if (_isLiked) {
        _likesCount += 1;
      } else if (_likesCount > 0) {
        _likesCount -= 1;
      }
    });
  }

  void _openProfile() {
    if (widget.onProfileTap != null) {
      widget.onProfileTap!();
      return;
    }

    final routeName = post.profileRouteName;
    if (routeName == null) {
      return;
    }
    Navigator.of(context).pushNamed(
      routeName,
      arguments: communityArgumentsForIdentity(
        routeName: routeName,
        title: post.author,
        avatarPath: post.avatarPath,
        subtitle: post.badge,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contentFontSize = post.showMetrics || post.hashTags.isNotEmpty
        ? 12.0
        : 10.0;
    final canOpenProfile =
        widget.onProfileTap != null || post.profileRouteName != null;

    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF8F8F8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: canOpenProfile ? _openProfile : null,
                  borderRadius: BorderRadius.circular(24),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          post.avatarPath,
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                post.author,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.title,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      height: 1,
                                    ),
                              ),
                              if (post.badge.isNotEmpty) ...[
                                const SizedBox(width: 4),
                                _BadgeChip(
                                  label: post.badge,
                                  style: post.badgeStyle,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            post.timeAgo,
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.textSoft,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w400,
                                  height: 1,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: widget.onMoreTap,
                  borderRadius: BorderRadius.circular(12),
                  child: SvgPicture.asset(
                    HomeBuilderSvgs.menuDots,
                    width: 24,
                    height: 24,
                    colorFilter: const ColorFilter.mode(
                      AppColors.textSoft,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              post.content,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF323F49),
                fontSize: contentFontSize,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            if (post.hashTags.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...post.hashTags.map(
                (tag) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: InkWell(
                    onTap: widget.onHashTagTap == null
                        ? null
                        : () => widget.onHashTagTap!(tag),
                    child: Text(
                      tag,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Divider(
              color: post.showMetrics
                  ? AppColors.cardBackground
                  : AppColors.border,
              height: 1,
            ),
            if (post.showMetrics) ...[
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.start,
                spacing: 9,
                runSpacing: 9,
                children: post.metrics
                    .map((metric) => _MetricChip(label: metric))
                    .toList(growable: false),
              ),
              const SizedBox(height: 16),
            ] else
              const SizedBox(height: 14),
            Row(
              children: [
                CommunityFooterAction(
                  label: 'اعجبني',
                  icon: _isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  filled: _isLiked,
                  onTap: _toggleLike,
                ),
                const SizedBox(width: 14),
                CommunityFooterAction(
                  label: post.commentsSummary,
                  icon: Icons.mode_comment_outlined,
                  onTap: widget.onTap,
                ),
                const Spacer(),
                Text(
                  post.timeAgo.contains('اليوم') ? 'منذ 3 دقائق' : post.timeAgo,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFB6C3CD),
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  _likesLabel,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFB6C3CD),
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    height: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, required this.style});

  final String label;
  final CommunityBadgeStyle style;

  @override
  Widget build(BuildContext context) {
    final isFilled = style == CommunityBadgeStyle.filled;
    final isCreator = style == CommunityBadgeStyle.creator;
    return Container(
      height: 19,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: isFilled
            ? AppColors.primarySurface
            : isCreator
            ? Colors.white
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isFilled
            ? null
            : Border.all(
                color: isCreator ? const Color(0xFF1ED29C) : AppColors.textSoft,
                width: 1,
              ),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: isFilled
              ? AppColors.primary
              : isCreator
              ? const Color(0xFF1ED29C)
              : AppColors.textSoft,
          fontSize: 8,
          fontWeight: FontWeight.w500,
          height: 1,
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: communityMetricChipColor,
        borderRadius: BorderRadius.circular(24),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: communityMetricTextColor,
          fontSize: 11,
          fontWeight: FontWeight.w400,
          height: 1,
        ),
      ),
    );
  }
}

class CommunityFooterAction extends StatelessWidget {
  const CommunityFooterAction({
    super.key,
    required this.label,
    required this.icon,
    this.filled = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: filled ? const Color(0xFFE32B3D) : AppColors.textMuted,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _CreatePostSheet extends StatefulWidget {
  const _CreatePostSheet({required this.onPublish});

  final ValueChanged<String> onPublish;

  @override
  State<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<_CreatePostSheet> {
  late final TextEditingController _controller;

  bool get _canPublish => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController()..addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleTextChanged)
      ..dispose();
    super.dispose();
  }

  void _handleTextChanged() => setState(() {});

  void _publish() {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      return;
    }

    widget.onPublish(content);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _canPublish ? _publish : null,
                      style: TextButton.styleFrom(
                        backgroundColor: _canPublish
                            ? AppColors.primary
                            : AppColors.cardBackground,
                        foregroundColor: _canPublish
                            ? Colors.white
                            : AppColors.textMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('نشر'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'إضافة منشور جديد',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF2B2F4E),
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFFB0B0B0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                maxLines: 5,
                minLines: 5,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: 'اكتب عن الكورس او الحدث بتاع اليوم ..',
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSoft,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  border: InputBorder.none,
                ),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF323F49),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  _canPublish
                      ? '#الحديث عن الموضة والجمال'
                      : '# اضافة اهتمام او حدث معين',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${5000 - _controller.text.runes.length} حرف متبقي',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSoft,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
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

class _PostActionsSheet extends StatelessWidget {
  const _PostActionsSheet({
    required this.onCopyLink,
    required this.onHide,
    required this.onReport,
  });

  final VoidCallback onCopyLink;
  final VoidCallback onHide;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFFCED7DE),
                  ),
                ),
              ),
              _PostActionTile(
                icon: Icons.link_rounded,
                label: 'مشاركة',
                color: const Color(0xFF4A5E6D),
                onTap: onCopyLink,
              ),
              const SizedBox(height: 18),
              _PostActionTile(
                icon: Icons.visibility_off_outlined,
                label: 'اخفاء المنشور',
                color: const Color(0xFF4A5E6D),
                onTap: onHide,
              ),
              const SizedBox(height: 18),
              _PostActionTile(
                icon: Icons.report_problem_outlined,
                label: 'ابلاغ',
                color: const Color(0xFFE32B3D),
                onTap: onReport,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostActionTile extends StatelessWidget {
  const _PostActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, color: color, size: 20),
        ],
      ),
    );
  }
}

class _WelcomeSheet extends StatelessWidget {
  const _WelcomeSheet({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              onPressed: onClose,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.placeholder,
              ),
            ),
          ),
          Image.asset(
            CommunityBuilderAssets.rulesIllustration,
            width: 142,
            height: 142,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 20),
          Text(
            'أهلاً بيك في مجتمع سومي!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF2B2F4E),
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'مجتمع Sumi هو المكان الأمثل لمشاركة وتبادل الأفكار حول أحدث صيحات الجمال والموضة. هنا، يمكنكِ طرح آرائك، واكتشاف النصائح الملهمة، والتفاعل مع مجتمع يهتم بالجمال ويهدف لتعزيز التواصل وتبادل المعرفة',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'قوانين المجتمع',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              children: const [
                TextSpan(
                  text:
                      'يرجى الالتزام بقوانين المجتمع للحفاظ على بيئة إيجابية وبنّاءة',
                  style: TextStyle(color: Color(0xFFE32B3D)),
                ),
                TextSpan(
                  text:
                      '. احرص على احترام جميع الأعضاء، وعدم نشر محتوى غير لائق أو مسيء. دعونا نعمل معاً لتحقيق أهداف المجتمع وتعزيز تجربة الجميع!',
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: onClose, child: const Text('موافق')),
          ),
        ],
      ),
    );
  }
}
