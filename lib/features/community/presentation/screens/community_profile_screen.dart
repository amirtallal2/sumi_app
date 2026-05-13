import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';
import 'community_screen.dart';
import 'community_shared.dart';

enum _ProfileSheetKind { followers, following, interests }

class CommunityProfileScreen extends StatefulWidget {
  const CommunityProfileScreen({super.key, this.profile = communityProfile});

  final CommunityProfileSummary profile;

  @override
  State<CommunityProfileScreen> createState() => _CommunityProfileScreenState();
}

class _CommunityProfileScreenState extends State<CommunityProfileScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(
      const ClipboardData(text: 'https://sumi.app/community/profile/ahmed'),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الملف الشخصي')));
  }

  Future<void> _openSheet(_ProfileSheetKind kind) async {
    final title = switch (kind) {
      _ProfileSheetKind.followers => '${widget.profile.followersCount} متابعين',
      _ProfileSheetKind.following => '1027 تتابع',
      _ProfileSheetKind.interests => '160 الاهتمامات',
    };

    final entries = switch (kind) {
      _ProfileSheetKind.followers => widget.profile.followers,
      _ProfileSheetKind.following => widget.profile.following,
      _ProfileSheetKind.interests => widget.profile.interests,
    };

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x730D0C0C),
      builder: (sheetContext) {
        return _ProfileListSheet(
          title: title,
          entries: entries,
          onClose: () => Navigator.of(sheetContext).pop(),
          onEntryTap: (entry) {
            Navigator.of(sheetContext).pop();
            Future<void>.delayed(const Duration(milliseconds: 120), () {
              if (!mounted) {
                return;
              }
              final inferredRoute =
                  entry.routeName ??
                  (entry.isTopic
                      ? AppRoutes.communityTopic
                      : AppRoutes.communityProfile);
              if (inferredRoute == AppRoutes.communityTopic) {
                Navigator.of(context).pushNamed(
                  AppRoutes.communityTopic,
                  arguments: communityArgumentsForListEntry(entry),
                );
                return;
              }
              Navigator.of(context).pushNamed(
                inferredRoute,
                arguments: communityArgumentsForListEntry(entry),
              );
            });
          },
        );
      },
    );
  }

  void _scrollToPosts() {
    if (!_scrollController.hasClients) {
      return;
    }

    _scrollController.animateTo(
      360,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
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
            child: _ProfileHeaderBackground(),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Row(
                    children: [
                      _ProfileHeaderAction(
                        icon: Icons.link_rounded,
                        backgroundColor: Colors.white,
                        iconColor: AppColors.primary,
                        onTap: _copyLink,
                      ),
                      const Spacer(),
                      _ProfileHeaderAction(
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
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 104),
                    children: [
                      _buildProfileHero(profile: profile),
                      const SizedBox(height: 20),
                      _AddPostCard(onTap: _scrollToPosts),
                      const SizedBox(height: 18),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: () =>
                              _openSheet(_ProfileSheetKind.interests),
                          child: const Text('عرض الاهتمامات'),
                        ),
                      ),
                      const SizedBox(height: 18),
                      ...profile.posts.map(
                        (post) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: CommunityPostCard(
                            post: post,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.communityPostDetails,
                              arguments: CommunityPostDetailsArgs(post: post),
                            ),
                            onProfileTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.communityProfile,
                              arguments: profile,
                            ),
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
        ],
      ),
    );
  }

  Widget _buildProfileHero({required CommunityProfileSummary profile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(48),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(44),
              child: Image.asset(profile.avatarPath, fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            profile.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 18,
            runSpacing: 8,
            children: [
              _ProfileMetaChip(
                text: profile.email,
                icon: Icons.mail_outline_rounded,
              ),
              _ProfileMetaChip(
                text: profile.role,
                icon: Icons.work_outline_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          profile.bio,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 18),
        _ProfileStatsRow(
          profile: profile,
          onPostsTap: _scrollToPosts,
          onFollowersTap: () => _openSheet(_ProfileSheetKind.followers),
          onFollowingTap: () => _openSheet(_ProfileSheetKind.following),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}

class _ProfileHeaderBackground extends StatelessWidget {
  const _ProfileHeaderBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF3E115A)),
        Positioned(
          top: -34,
          left: -48,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
                width: 1,
              ),
            ),
          ),
        ),
        Positioned(
          top: 36,
          right: -64,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.09),
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileMetaChip extends StatelessWidget {
  const _ProfileMetaChip({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF7991A4),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 4),
        Icon(icon, size: 16, color: const Color(0xFF7991A4)),
      ],
    );
  }
}

class _ProfileStatsRow extends StatelessWidget {
  const _ProfileStatsRow({
    required this.profile,
    required this.onPostsTap,
    required this.onFollowersTap,
    required this.onFollowingTap,
  });

  final CommunityProfileSummary profile;
  final VoidCallback onPostsTap;
  final VoidCallback onFollowersTap;
  final VoidCallback onFollowingTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          Expanded(
            child: _ProfileStatItem(
              value: profile.followingCount,
              label: 'تتابع',
              onTap: onFollowingTap,
            ),
          ),
          const _ProfileVerticalDivider(),
          Expanded(
            child: _ProfileStatItem(
              value: profile.followersCount,
              label: 'متابعين',
              onTap: onFollowersTap,
            ),
          ),
          const _ProfileVerticalDivider(),
          Expanded(
            child: _ProfileStatItem(
              value: profile.postsCount,
              label: 'المشاركات',
              onTap: onPostsTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatItem extends StatelessWidget {
  const _ProfileStatItem({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.title,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileVerticalDivider extends StatelessWidget {
  const _ProfileVerticalDivider();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 54,
      child: VerticalDivider(color: AppColors.border, thickness: 1, width: 1),
    );
  }
}

class _AddPostCard extends StatelessWidget {
  const _AddPostCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 74,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'اضغط لإضافة منشور جديد عن حدث',
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.post_add_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileListSheet extends StatefulWidget {
  const _ProfileListSheet({
    required this.title,
    required this.entries,
    required this.onClose,
    required this.onEntryTap,
  });

  final String title;
  final List<CommunityProfileListEntry> entries;
  final VoidCallback onClose;
  final ValueChanged<CommunityProfileListEntry> onEntryTap;

  @override
  State<_ProfileListSheet> createState() => _ProfileListSheetState();
}

class _ProfileListSheetState extends State<_ProfileListSheet> {
  late final Set<int> _activeActionIndices;

  @override
  void initState() {
    super.initState();
    _activeActionIndices = <int>{
      for (var index = 0; index < widget.entries.length; index += 1)
        if (widget.entries[index].showAction) index,
    };
  }

  void _toggleAction(int index) {
    setState(() {
      if (_activeActionIndices.contains(index)) {
        _activeActionIndices.remove(index);
      } else {
        _activeActionIndices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.78,
        ),
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 24),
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
                color: const Color(0xFFE4E9EE),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: IconButton(
                      onPressed: widget.onClose,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(color: AppColors.border, height: 1),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                shrinkWrap: true,
                itemCount: widget.entries.length,
                separatorBuilder: (_, _) =>
                    const Divider(color: Color(0xFFF3F5F8), height: 1),
                itemBuilder: (context, index) {
                  final entry = widget.entries[index];
                  return _ProfileListTile(
                    entry: entry,
                    showAction: entry.showAction,
                    isActionActive: _activeActionIndices.contains(index),
                    onActionTap: entry.showAction
                        ? () => _toggleAction(index)
                        : null,
                    onTap: () => widget.onEntryTap(entry),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileListTile extends StatelessWidget {
  const _ProfileListTile({
    required this.entry,
    required this.showAction,
    required this.isActionActive,
    required this.onTap,
    this.onActionTap,
  });

  final CommunityProfileListEntry entry;
  final bool showAction;
  final bool isActionActive;
  final VoidCallback onTap;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: entry.isTopic || entry.routeName != null ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            if (showAction)
              OutlinedButton(
                onPressed: onActionTap,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(81, 29),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: isActionActive
                        ? const Color(0xFFD6DEE7)
                        : const Color(0xFFAAB9C5),
                  ),
                  foregroundColor: isActionActive
                      ? const Color(0xFFB6C3CD)
                      : const Color(0xFFAAB9C5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: Text(isActionActive ? 'الغاء المتابعة' : 'متابعة'),
              )
            else
              const SizedBox.shrink(),
            if (showAction) const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontWeight: entry.isTopic
                          ? FontWeight.w800
                          : FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.subtitle,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              padding: EdgeInsets.all(entry.usesIconBadge ? 8 : 0),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                shape: BoxShape.circle,
                border: entry.usesIconBadge
                    ? Border.all(color: const Color(0xFFF1F3F9))
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  entry.imagePath,
                  fit: entry.usesIconBadge ? BoxFit.contain : BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeaderAction extends StatelessWidget {
  const _ProfileHeaderAction({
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
