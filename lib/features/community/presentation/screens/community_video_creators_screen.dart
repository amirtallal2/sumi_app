import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';
import 'community_shared.dart';

class CommunityVideoCreatorsScreen extends StatefulWidget {
  const CommunityVideoCreatorsScreen({super.key});

  @override
  State<CommunityVideoCreatorsScreen> createState() =>
      _CommunityVideoCreatorsScreenState();
}

class _CommunityVideoCreatorsScreenState
    extends State<CommunityVideoCreatorsScreen> {
  late final Set<String> _followingTitles;

  List<CommunityProfileListEntry> get _entries => <CommunityProfileListEntry>[
    ...communityVideoFeaturedCreators,
    ...communityFollowersEntries
        .where((entry) => !entry.isTopic)
        .where(
          (entry) => !communityVideoFeaturedCreators.any(
            (featured) => featured.title == entry.title,
          ),
        )
        .take(6),
  ];

  @override
  void initState() {
    super.initState();
    _followingTitles = communityVideoFeaturedCreators
        .map((entry) => entry.title)
        .toSet();
  }

  void _toggleFollow(String title) {
    setState(() {
      if (_followingTitles.contains(title)) {
        _followingTitles.remove(title);
      } else {
        _followingTitles.add(title);
      }
    });
  }

  void _openProfile(CommunityProfileListEntry entry) {
    final routeName = entry.routeName ?? AppRoutes.communityProfile;
    final arguments = communityArgumentsForListEntry(entry);
    Navigator.of(context).pushNamed(routeName, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  CommunityBackButton(
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  Text(
                    'صناع المحتوى الأشهر',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Expanded(
                child: ListView.separated(
                  itemCount: _entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 18),
                  itemBuilder: (context, index) {
                    final entry = _entries[index];
                    final isFollowing = _followingTitles.contains(entry.title);
                    return _CreatorListTile(
                      entry: entry,
                      isFollowing: isFollowing,
                      onFollowTap: () => _toggleFollow(entry.title),
                      onTap: () => _openProfile(entry),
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

class _CreatorListTile extends StatelessWidget {
  const _CreatorListTile({
    required this.entry,
    required this.isFollowing,
    required this.onFollowTap,
    required this.onTap,
  });

  final CommunityProfileListEntry entry;
  final bool isFollowing;
  final VoidCallback onFollowTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onFollowTap,
          borderRadius: BorderRadius.circular(100),
          child: Container(
            width: 82,
            height: 36,
            decoration: BoxDecoration(
              color: isFollowing ? AppColors.primary : AppColors.primarySurface,
              borderRadius: BorderRadius.circular(100),
            ),
            alignment: Alignment.center,
            child: Text(
              isFollowing ? 'الغاء المتابعة' : 'متابعة',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isFollowing ? Colors.white : AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.title,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF8A8FA3),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    entry.imagePath,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
