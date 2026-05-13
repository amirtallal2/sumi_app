import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';
import 'community_shared.dart';

class CommunityVideoScreen extends StatefulWidget {
  const CommunityVideoScreen({super.key});

  @override
  State<CommunityVideoScreen> createState() => _CommunityVideoScreenState();
}

class _CommunityVideoScreenState extends State<CommunityVideoScreen> {
  late String _selectedCategory;

  List<CommunityProfileListEntry> get _creatorEntries => [
    ...communityVideoFeaturedCreators,
    ...communityFollowersEntries.take(2),
  ];

  List<String> get _categories => [
    'الكل',
    ...communityVideoEntries.map((entry) => entry.category).toSet(),
  ];

  List<CommunityVideoEntry> get _visibleEntries {
    if (_selectedCategory == 'الكل') {
      return communityVideoEntries;
    }
    return communityVideoEntries
        .where((entry) => entry.category == _selectedCategory)
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = _categories.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const CommunityBottomNavigation(
        currentTab: CommunityNavTab.video,
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 108),
          children: [
            _VideoSearchField(
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.search, arguments: 'الفيديو'),
            ),
            const SizedBox(height: 12),
            _VideoReelsStrip(entries: communityVideoEntries.take(4).toList()),
            const SizedBox(height: 20),
            _CreatorsHeader(
              onViewAllTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.communityVideoCreators),
            ),
            const SizedBox(height: 12),
            _CreatorsStrip(entries: _creatorEntries),
            const SizedBox(height: 16),
            _VideoCategoryChips(
              categories: _categories,
              selectedCategory: _selectedCategory,
              onChanged: (category) =>
                  setState(() => _selectedCategory = category),
            ),
            const SizedBox(height: 18),
            _VideoSectionTitle(
              title: _selectedCategory == 'الكل'
                  ? 'الأكثر مشاهده'
                  : 'نتائج $_selectedCategory',
            ),
            const SizedBox(height: 14),
            if (_visibleEntries.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FB),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'لا توجد فيديوهات في هذا التصنيف الآن.',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    height: 1.6,
                  ),
                ),
              )
            else
              ..._visibleEntries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _VideoFeatureCard(entry: entry),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VideoSearchField extends StatelessWidget {
  const _VideoSearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              color: AppColors.placeholder,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'البحث عن المحتوي',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.placeholder,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoReelsStrip extends StatelessWidget {
  const _VideoReelsStrip({required this.entries});

  final List<CommunityVideoEntry> entries;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        reverse: false,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return InkWell(
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.communityVideoDetails,
              arguments: CommunityVideoDetailsArgs(entry: entry),
            ),
            borderRadius: BorderRadius.circular(21),
            child: SizedBox(
              width: 118,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(21),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(entry.imagePath, fit: BoxFit.cover),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.08),
                              Colors.black.withValues(alpha: 0.56),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 10,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_circle_outline_rounded,
                            color: Colors.white,
                            size: 11,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '3.7 ألف مشاهدة',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w500,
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
          );
        },
      ),
    );
  }
}

class _CreatorsHeader extends StatelessWidget {
  const _CreatorsHeader({required this.onViewAllTap});

  final VoidCallback onViewAllTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextButton(
          onPressed: onViewAllTap,
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          child: Text(
            'عرض الكل',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const Spacer(),
        Text(
          'الأكثر متابعة (36)',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CreatorsStrip extends StatelessWidget {
  const _CreatorsStrip({required this.entries});

  final List<CommunityProfileListEntry> entries;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 94,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        reverse: false,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return InkWell(
            onTap: () => Navigator.of(context).pushNamed(
              entry.routeName ?? AppRoutes.communityProfile,
              arguments: communityArgumentsForListEntry(entry),
            ),
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 67,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(33.5),
                    child: Image.asset(
                      entry.imagePath,
                      width: 67,
                      height: 67,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF4A5E6D),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _VideoCategoryChips extends StatelessWidget {
  const _VideoCategoryChips({
    required this.categories,
    required this.selectedCategory,
    required this.onChanged,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onChanged;

  String _emojiForCategory(String label) {
    if (label.contains('الموضة') || label.contains('الجمال')) {
      return '👗';
    }
    if (label.contains('ناشيونال') || label.contains('وثائق')) {
      return '🌍';
    }
    if (label == 'الكل') {
      return '🎬';
    }
    return '📹';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        reverse: false,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          return _VideoCategoryChip(
            label: category,
            emoji: _emojiForCategory(category),
            selected: category == selectedCategory,
            onTap: () => onChanged(category),
          );
        },
      ),
    );
  }
}

class _VideoCategoryChip extends StatelessWidget {
  const _VideoCategoryChip({
    required this.label,
    required this.emoji,
    this.selected = false,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: selected ? null : Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected ? Colors.white : const Color(0xFFB6C3CD),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoSectionTitle extends StatelessWidget {
  const _VideoSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.right,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: AppColors.title,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _VideoFeatureCard extends StatelessWidget {
  const _VideoFeatureCard({required this.entry});

  final CommunityVideoEntry entry;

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
      borderRadius: BorderRadius.circular(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 250,
                  child: Image.asset(entry.imagePath, fit: BoxFit.cover),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.46),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  bottom: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC181A20),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      entry.duration,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.title,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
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
                        color: AppColors.title,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => _openCreator(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Text(
                        entry.creatorName,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.title,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      alignment: WrapAlignment.start,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(
                          entry.category,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: const Color(0xFF616161),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const _VideoMetaDot(),
                        Text(
                          entry.timeAgo,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const _VideoMetaDot(),
                        Text(
                          entry.views.replaceFirst(' مشاهدة', ''),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: const Color(0xFF616161),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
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
            ],
          ),
        ],
      ),
    );
  }
}

class _VideoMetaDot extends StatelessWidget {
  const _VideoMetaDot();

  @override
  Widget build(BuildContext context) {
    return Text(
      '•',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: const Color(0xFF616161),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
