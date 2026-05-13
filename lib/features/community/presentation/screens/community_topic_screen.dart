import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';
import 'community_screen.dart';
import 'community_shared.dart';

class CommunityTopicScreen extends StatefulWidget {
  const CommunityTopicScreen({super.key, this.topic = communityDefaultTopic});

  final CommunityTopic topic;

  @override
  State<CommunityTopicScreen> createState() => _CommunityTopicScreenState();
}

class _CommunityTopicScreenState extends State<CommunityTopicScreen> {
  late bool _isFollowing;

  @override
  void initState() {
    super.initState();
    _isFollowing = widget.topic.isFollowing;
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
          const Positioned.fill(child: ColoredBox(color: Colors.white)),
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 284,
            child: ColoredBox(color: AppColors.primary),
          ),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                  child: Row(
                    children: [const CommunityBackButton(), const Spacer()],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                  child: _TopicHero(
                    topic: widget.topic,
                    isFollowing: _isFollowing,
                    onToggleFollow: () {
                      setState(() => _isFollowing = !_isFollowing);
                    },
                  ),
                ),
                const SizedBox(height: 26),
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 112),
                    child: Column(
                      children: widget.topic.posts
                          .map(
                            (post) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: CommunityPostCard(
                                post: post,
                                onTap: () => Navigator.of(context).pushNamed(
                                  AppRoutes.communityPostDetails,
                                  arguments: CommunityPostDetailsArgs(
                                    post: post,
                                  ),
                                ),
                                onHashTagTap: (_) {},
                              ),
                            ),
                          )
                          .toList(growable: false),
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

class _TopicHero extends StatelessWidget {
  const _TopicHero({
    required this.topic,
    required this.isFollowing,
    required this.onToggleFollow,
  });

  final CommunityTopic topic;
  final bool isFollowing;
  final VoidCallback onToggleFollow;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 61,
              height: 61,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.28),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                topic.emoji,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontSize: 29, height: 1),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _TopicStat(
                      value: topic.postsCount,
                      label: 'المشاركات',
                    ),
                  ),
                  const _TopicDivider(),
                  Expanded(
                    child: _TopicStat(
                      value: topic.interactionsCount,
                      label: 'عدد التفاعلات',
                    ),
                  ),
                  const _TopicDivider(),
                  Expanded(
                    child: _TopicStat(
                      value: topic.followersCount,
                      label: 'المتابعين',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            OutlinedButton(
              onPressed: onToggleFollow,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(88, 38),
                side: const BorderSide(color: Colors.white),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(
                isFollowing ? 'الغاء المتابعة' : 'متابعة',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                topic.title,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TopicStat extends StatelessWidget {
  const _TopicStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            height: 1.39,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.border,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _TopicDivider extends StatelessWidget {
  const _TopicDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 49, color: const Color(0x40F8F8F8));
  }
}
