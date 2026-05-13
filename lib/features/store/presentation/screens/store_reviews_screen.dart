import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/store_profile_data.dart';
import 'store_message_screen.dart';

class StoreReviewsScreen extends StatefulWidget {
  const StoreReviewsScreen({super.key});

  @override
  State<StoreReviewsScreen> createState() => _StoreReviewsScreenState();
}

class _StoreReviewsScreenState extends State<StoreReviewsScreen> {
  late final List<_FeedbackState> _allItems;
  late final TextEditingController _searchController;
  int _visibleCount = 3;
  bool _verifiedOnly = false;
  String _selectedSort = 'الأكثر فائدة';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController()
      ..addListener(() => setState(() {}));
    _allItems = List<_FeedbackState>.generate(
      9,
      (index) =>
          _FeedbackState(storeFeedbackItems[index % storeFeedbackItems.length]),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = _sortedItems;
    final visibleItems = filteredItems
        .take(_visibleCount)
        .toList(growable: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ),
                const Spacer(),
                Text(
                  'تقييمات العملاء للمتجر',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.storeMessage,
                    arguments: const StoreMessageArgs(
                      initialMessage:
                          'مرحبًا، أريد الاستفسار عن تقييمات وتجارب العملاء في المتجر.',
                    ),
                  ),
                  child: const Text('راسل المتجر'),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                reverse: false,
                children: [
                  _SortChip(
                    label: 'الأكثر فائدة',
                    selected: _selectedSort == 'الأكثر فائدة',
                    onTap: () => setState(() => _selectedSort = 'الأكثر فائدة'),
                  ),
                  const SizedBox(width: 8),
                  _SortChip(
                    label: 'الأحدث',
                    selected: _selectedSort == 'الأحدث',
                    onTap: () => setState(() => _selectedSort = 'الأحدث'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('الطلبات المؤكدة فقط'),
                    selected: _verifiedOnly,
                    backgroundColor: Colors.white,
                    selectedColor: AppColors.primarySurface,
                    side: const BorderSide(color: AppColors.border),
                    labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _verifiedOnly
                          ? AppColors.primary
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (value) =>
                        setState(() => _verifiedOnly = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: TextField(
                controller: _searchController,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: 'ابحث داخل التقييمات',
                  hintStyle: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.textSoft),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  suffixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSoft,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: storeFeedbackBreakdown
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _BreakdownRow(
                          stars: item.$1,
                          countLabel: item.$2,
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            ),
            const SizedBox(height: 18),
            if (filteredItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  'لا توجد تقييمات مطابقة للبحث أو الفلتر الحالي.',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    height: 1.6,
                  ),
                ),
              )
            else
              ...visibleItems.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _StoreFeedbackCard(
                    item: item,
                    onVote: (isLike) {
                      setState(() => item.toggleVote(isLike));
                    },
                  ),
                ),
              ),
            if (_visibleCount < filteredItems.length)
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    final nextVisible = _visibleCount + 3;
                    _visibleCount = nextVisible > filteredItems.length
                        ? filteredItems.length
                        : nextVisible;
                  });
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('تحميل المزيد'),
              ),
          ],
        ),
      ),
    );
  }

  List<_FeedbackState> get _sortedItems {
    final filtered = _verifiedOnly
        ? _allItems.where((item) => item.item.verifiedOrder).toList()
        : List<_FeedbackState>.of(_allItems);
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      filtered.removeWhere(
        (item) =>
            !item.item.author.contains(query) &&
            !item.item.comment.contains(query),
      );
    }
    if (_selectedSort == 'الأحدث') {
      return filtered.reversed.toList(growable: false);
    }
    filtered.sort((a, b) => b.helpfulness.compareTo(a.helpfulness));
    return filtered;
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.stars, required this.countLabel});

  final String stars;
  final String countLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          countLabel,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              minHeight: 10,
              value: 0.72,
              backgroundColor: Color(0xFFF1F4F7),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          stars,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _StoreFeedbackCard extends StatelessWidget {
  const _StoreFeedbackCard({required this.item, required this.onVote});

  final _FeedbackState item;
  final ValueChanged<bool> onVote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _VoteChip(
                icon: Icons.thumb_down_alt_outlined,
                label: '${item.dislikes}',
                active: item.userVote == _VoteType.dislike,
                onTap: () => onVote(false),
              ),
              const SizedBox(width: 8),
              _VoteChip(
                icon: Icons.thumb_up_alt_outlined,
                label: '${item.likes}',
                active: item.userVote == _VoteType.like,
                onTap: () => onVote(true),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.item.author,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (item.item.verifiedOrder)
                    Text(
                      'طلبية مؤكدة',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF1AB385),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.item.comment,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _VoteChip extends StatelessWidget {
  const _VoteChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primarySurface : const Color(0xFFF8F9FB),
          borderRadius: BorderRadius.circular(999),
          border: active ? Border.all(color: AppColors.primary) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: active ? AppColors.primary : AppColors.title,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              icon,
              color: active ? AppColors.primary : AppColors.textMuted,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySurface : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: selected ? AppColors.primary : AppColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

enum _VoteType { like, dislike }

class _FeedbackState {
  _FeedbackState(this.item) : likes = item.likes, dislikes = item.dislikes;

  final StoreFeedbackItem item;
  int likes;
  int dislikes;
  _VoteType? userVote;

  int get helpfulness => likes - dislikes;

  void toggleVote(bool isLike) {
    final next = isLike ? _VoteType.like : _VoteType.dislike;
    if (userVote == next) {
      if (next == _VoteType.like) {
        likes -= 1;
      } else {
        dislikes -= 1;
      }
      userVote = null;
      return;
    }
    if (userVote == _VoteType.like) {
      likes -= 1;
    }
    if (userVote == _VoteType.dislike) {
      dislikes -= 1;
    }
    if (next == _VoteType.like) {
      likes += 1;
    } else {
      dislikes += 1;
    }
    userVote = next;
  }
}
