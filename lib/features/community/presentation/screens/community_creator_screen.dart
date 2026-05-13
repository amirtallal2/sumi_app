import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';
import 'community_screen.dart';
import 'community_shared.dart';

enum _CreatorTab { diaries, reels, videos }

class CommunityCreatorScreen extends StatefulWidget {
  const CommunityCreatorScreen({
    super.key,
    this.profile = communityCreatorProfile,
  });

  final CommunityCreatorProfile profile;

  @override
  State<CommunityCreatorScreen> createState() => _CommunityCreatorScreenState();
}

class _CommunityCreatorScreenState extends State<CommunityCreatorScreen> {
  _CreatorTab _currentTab = _CreatorTab.diaries;
  late bool _isFollowing;

  @override
  void initState() {
    super.initState();
    _isFollowing = widget.profile.isFollowing;
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(
      const ClipboardData(text: 'https://sumi.app/community/creator/kholoud'),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الحساب')));
  }

  Future<void> _openReel(int index) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.communityCreatorReels,
      arguments: CommunityCreatorReelsArgs(
        profile: widget.profile,
        initialIndex: index,
      ),
    );
  }

  Future<void> _openVideo(int index) async {
    final video = widget.profile.videos[index];
    await Navigator.of(context).pushNamed(
      AppRoutes.communityVideoDetails,
      arguments: CommunityVideoDetailsArgs(
        entry: CommunityVideoEntry(
          title: video.title,
          category: 'الفيديو',
          views: video.views,
          timeAgo: video.timeAgo,
          duration: video.duration,
          imagePath: video.imagePath,
          videoUrl: video.videoUrl,
          creatorName: widget.profile.name,
          creatorRole: widget.profile.role,
          creatorAvatarPath: widget.profile.avatarPath,
          creatorRouteName: AppRoutes.communityCreator,
          description: widget.profile.description.replaceFirst(
            ' عرض المزيد',
            '',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const CommunityBottomNavigation(
        currentTab: CommunityNavTab.community,
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: Colors.white)),
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 209,
            child: _CreatorHeaderBackground(),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Row(
                    children: [
                      _CreatorHeaderAction(
                        icon: Icons.link_rounded,
                        backgroundColor: Colors.white,
                        iconColor: AppColors.primary,
                        onTap: _copyLink,
                      ),
                      const Spacer(),
                      _CreatorHeaderAction(
                        icon: Icons.arrow_forward_rounded,
                        backgroundColor: const Color(0xFFF8F8F8),
                        iconColor: AppColors.title,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 34, 24, 108),
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: _CreatorHero(
                              profile: profile,
                              isFollowing: _isFollowing,
                              onToggleFollow: () =>
                                  setState(() => _isFollowing = !_isFollowing),
                            ),
                          ),
                          const Positioned(
                            left: 0,
                            top: 0,
                            child: _CreatorVerifiedChip(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _CreatorTabs(
                        currentTab: _currentTab,
                        onChanged: (tab) => setState(() => _currentTab = tab),
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: KeyedSubtree(
                          key: ValueKey(_currentTab),
                          child: _CreatorTabContent(
                            tab: _currentTab,
                            profile: profile,
                            onReelTap: _openReel,
                            onVideoTap: _openVideo,
                            onProfileTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.communityCreator,
                              arguments: profile,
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
        ],
      ),
    );
  }
}

class _CreatorHeaderBackground extends StatelessWidget {
  const _CreatorHeaderBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.primary),
        Positioned(
          top: -42,
          left: -50,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
          ),
        ),
        Positioned(
          top: 26,
          right: -82,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
          ),
        ),
      ],
    );
  }
}

class _CreatorVerifiedChip extends StatelessWidget {
  const _CreatorVerifiedChip();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'صانع محتوى',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 5),
        SvgPicture.string(_CreatorSvgs.certificateCheck, width: 20, height: 20),
      ],
    );
  }
}

class _CreatorHero extends StatelessWidget {
  const _CreatorHero({
    required this.profile,
    required this.isFollowing,
    required this.onToggleFollow,
  });

  final CommunityCreatorProfile profile;
  final bool isFollowing;
  final VoidCallback onToggleFollow;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 123,
              height: 36,
              child: FilledButton(
                onPressed: onToggleFollow,
                style: FilledButton.styleFrom(
                  backgroundColor: isFollowing
                      ? const Color(0xFFF1E5FB)
                      : AppColors.primary,
                  foregroundColor: isFollowing
                      ? AppColors.primary
                      : Colors.white,
                  textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: Text(isFollowing ? 'متابع' : 'متابعة'),
              ),
            ),
            const SizedBox(width: 14),
            Column(
              children: [
                Text(
                  profile.followersCount,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'متابعين',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF637D92),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: 96,
              height: 96,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(48),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(44),
                child: Image.asset(
                  profile.avatarPath,
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          profile.name,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          profile.role,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF637D92),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: profile.stats
              .map((stat) => Expanded(child: _CreatorStatItem(stat: stat)))
              .toList(growable: false),
        ),
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: profile.description.replaceFirst(' عرض المزيد', ''),
              ),
              const TextSpan(text: ' '),
              const TextSpan(
                text: 'عرض المزيد',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

class _CreatorStatItem extends StatelessWidget {
  const _CreatorStatItem({required this.stat});

  final CommunityCreatorStat stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: Color(0xFFF8F8F8),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(stat.icon, size: 16, color: const Color(0xFF637D92)),
        ),
        const SizedBox(height: 2),
        Text(
          stat.value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF637D92),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _CreatorHeaderAction extends StatelessWidget {
  const _CreatorHeaderAction({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(60),
      child: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 24, color: iconColor),
      ),
    );
  }
}

class _CreatorTabs extends StatelessWidget {
  const _CreatorTabs({required this.currentTab, required this.onChanged});

  final _CreatorTab currentTab;
  final ValueChanged<_CreatorTab> onChanged;

  @override
  Widget build(BuildContext context) {
    const items = <({String label, String iconSvg, _CreatorTab tab})>[
      (
        label: 'الفيديوهات',
        iconSvg: _CreatorSvgs.videos,
        tab: _CreatorTab.videos,
      ),
      (label: 'الريلز', iconSvg: _CreatorSvgs.reels, tab: _CreatorTab.reels),
      (
        label: 'اليوميات',
        iconSvg: _CreatorSvgs.diaries,
        tab: _CreatorTab.diaries,
      ),
    ];

    return Row(
      children: items
          .map(
            (item) => Expanded(
              child: InkWell(
                onTap: () => onChanged(item.tab),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _CreatorTabItem(
                    label: item.label,
                    iconSvg: item.iconSvg,
                    isActive: currentTab == item.tab,
                  ),
                ),
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _CreatorTabItem extends StatelessWidget {
  const _CreatorTabItem({
    required this.label,
    required this.iconSvg,
    required this.isActive,
  });

  final String label;
  final String iconSvg;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : const Color(0xFFC2CDD6);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              SvgPicture.string(
                iconSvg,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
            ],
          ),
        ),
        Container(
          height: isActive ? 2 : 1,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ],
    );
  }
}

class _CreatorTabContent extends StatelessWidget {
  const _CreatorTabContent({
    required this.tab,
    required this.profile,
    required this.onReelTap,
    required this.onVideoTap,
    required this.onProfileTap,
  });

  final _CreatorTab tab;
  final CommunityCreatorProfile profile;
  final ValueChanged<int> onReelTap;
  final ValueChanged<int> onVideoTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    switch (tab) {
      case _CreatorTab.diaries:
        return Column(
          children: profile.dailyPosts
              .map(
                (post) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: CommunityPostCard(
                    post: post,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.communityPostDetails,
                      arguments: CommunityPostDetailsArgs(post: post),
                    ),
                    onProfileTap: onProfileTap,
                    onHashTagTap: (_) => Navigator.of(context).pushNamed(
                      AppRoutes.communityTopic,
                      arguments: communityDefaultTopic,
                    ),
                  ),
                ),
              )
              .toList(growable: false),
        );
      case _CreatorTab.reels:
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: profile.reels.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.66,
          ),
          itemBuilder: (context, index) {
            return _CreatorReelCard(
              reel: profile.reels[index],
              onTap: () => onReelTap(index),
            );
          },
        );
      case _CreatorTab.videos:
        return Column(
          children: profile.videos
              .asMap()
              .entries
              .map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _CreatorVideoCard(
                    video: entry.value,
                    onTap: () => onVideoTap(entry.key),
                  ),
                ),
              )
              .toList(growable: false),
        );
    }
  }
}

class _CreatorReelCard extends StatelessWidget {
  const _CreatorReelCard({required this.reel, required this.onTap});

  final CommunityCreatorReel reel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(reel.imagePath, fit: BoxFit.cover),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.08),
                      Colors.black.withValues(alpha: 0.38),
                    ],
                  ),
                ),
              ),
            ),
            const Center(
              child: Icon(
                Icons.play_circle_fill_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  reel.duration,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontSize: 10,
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

class _CreatorVideoCard extends StatelessWidget {
  const _CreatorVideoCard({required this.video, required this.onTap});

  final CommunityCreatorVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF1F3F9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 382 / 250,
                    child: Image.asset(video.imagePath, fit: BoxFit.cover),
                  ),
                  const Positioned.fill(
                    child: Center(
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        video.duration,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${video.views} مشاهدة • ${video.timeAgo}',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSoft,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class _CreatorSvgs {
  static const certificateCheck = '''
<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.5 10L9.16667 11.6667L12.5 8.33333M10 2.5L11.5917 4.05956L13.75 3.50481L14.3487 5.65129L16.4952 6.25L15.9404 8.40826L17.5 10L15.9404 11.5917L16.4952 13.75L14.3487 14.3487L13.75 16.4952L11.5917 15.9404L10 17.5L8.40826 15.9404L6.25 16.4952L5.65129 14.3487L3.50481 13.75L4.05956 11.5917L2.5 10L4.05956 8.40826L3.50481 6.25L5.65129 5.65129L6.25 3.50481L8.40826 4.05956L10 2.5Z" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const diaries = '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5 3C4.44772 3 4 3.44772 4 4C4 4.55228 4.44772 5 5 5H19C19.5523 5 20 4.55228 20 4C20 3.44772 19.5523 3 19 3H5Z" fill="currentColor"/>
<path d="M4 6C3.44772 6 3 6.44772 3 7C3 7.55228 3.44772 8 4 8H20C20.5523 8 21 7.55228 21 7C21 6.44772 20.5523 6 20 6H4Z" fill="currentColor"/>
<path d="M10 15C10 14.8861 10.0693 14.6606 10.4334 14.4178C10.7905 14.1798 11.3415 14 12 14C12.6585 14 13.2095 14.1798 13.5666 14.4178C13.9307 14.6606 14 14.8861 14 15C14 15.1139 13.9307 15.3394 13.5666 15.5822C13.2095 15.8202 12.6585 16 12 16C11.3415 16 10.7905 15.8202 10.4334 15.5822C10.0693 15.3394 10 15.1139 10 15Z" fill="currentColor"/>
<path fill-rule="evenodd" clip-rule="evenodd" d="M5.61403 9H18.3867C18.8133 8.99998 19.1942 8.99995 19.5088 9.02663C19.8432 9.055 20.2005 9.11928 20.5439 9.30741C21.0369 9.57744 21.4244 10.0057 21.6441 10.5231C21.7971 10.8835 21.8255 11.2454 21.8205 11.581C21.8157 11.8967 21.7778 12.2757 21.7353 12.7002L21.2799 17.254C21.2321 17.7322 21.1907 18.1471 21.1294 18.4885C21.0643 18.8506 20.9652 19.2067 20.7619 19.545C20.4567 20.0531 20.0078 20.4594 19.4718 20.7125C19.115 20.8811 18.7508 20.9443 18.384 20.973C18.0382 21 17.6213 21 17.1407 21H6.86004C6.37947 21 5.96247 21 5.6167 20.973C5.24991 20.9443 4.88567 20.8811 4.52887 20.7125C3.99293 20.4594 3.54401 20.0531 3.23875 19.545C3.03552 19.2067 2.93636 18.8506 2.87134 18.4885C2.81003 18.1471 2.76856 17.7322 2.72075 17.254L2.26538 12.7002C2.2229 12.2757 2.18498 11.8967 2.18023 11.581C2.17517 11.2454 2.20359 10.8835 2.35661 10.5231C2.57625 10.0057 2.96382 9.57744 3.45676 9.30741C3.8002 9.11928 4.1575 9.055 4.4919 9.02663C4.80644 8.99995 5.18739 8.99998 5.61403 9ZM9.32398 12.7537C10.0526 12.268 11.0017 12 12 12C12.9983 12 13.9474 12.268 14.676 12.7537C15.3977 13.2349 16 14.0093 16 15C16 15.9907 15.3977 16.7651 14.676 17.2463C13.9474 17.732 12.9983 18 12 18C11.0017 18 10.0526 17.732 9.32398 17.2463C8.6023 16.7651 8 15.9907 8 15C8 14.0093 8.6023 13.2349 9.32398 12.7537Z" fill="currentColor"/>
</svg>
''';

  static const reels = '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.5 13V9M12.5 9H8.5M12.5 9L6.5 15M16 10L18.5768 8.45392C19.3699 7.97803 19.7665 7.74009 20.0928 7.77051C20.3773 7.79703 20.6369 7.944 20.806 8.17433C21 8.43848 21 8.90095 21 9.8259V14.1741C21 15.099 21 15.5615 20.806 15.8257C20.6369 16.056 20.3773 16.203 20.0928 16.2295C19.7665 16.2599 19.3699 16.022 18.5768 15.5461L16 14M6.2 18H12.8C13.9201 18 14.4802 18 14.908 17.782C15.2843 17.5903 15.5903 17.2843 15.782 16.908C16 16.4802 16 15.9201 16 14.8V9.2C16 8.0799 16 7.51984 15.782 7.09202C15.5903 6.71569 15.2843 6.40973 14.908 6.21799C14.4802 6 13.9201 6 12.8 6H6.2C5.0799 6 4.51984 6 4.09202 6.21799C3.71569 6.40973 3.40973 6.71569 3.21799 7.09202C3 7.51984 3 8.0799 3 9.2V14.8C3 15.9201 3 16.4802 3.21799 16.908C3.40973 17.2843 3.71569 17.5903 4.09202 17.782C4.51984 18 5.07989 18 6.2 18Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const videos = '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8 7H12M15 15H16M8 11H16M8 16L9 17L11 15M7.2 21H16.8C17.9201 21 18.4802 21 18.908 20.782C19.2843 20.5903 19.5903 20.2843 19.782 19.908C20 19.4802 20 18.9201 20 17.8V6.2C20 5.0799 20 4.51984 19.782 4.09202C19.5903 3.71569 19.2843 3.40973 18.908 3.21799C18.4802 3 17.9201 3 16.8 3H7.2C6.0799 3 5.51984 3 5.09202 3.21799C4.71569 3.40973 4.40973 3.71569 4.21799 4.09202C4 4.51984 4 5.07989 4 6.2V17.8C4 18.9201 4 19.4802 4.21799 19.908C4.40973 20.2843 4.71569 20.5903 5.09202 20.782C5.51984 21 6.07989 21 7.2 21Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
}
