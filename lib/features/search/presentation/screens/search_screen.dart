import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../booking/presentation/data/booking_data.dart';
import '../../../community/presentation/data/community_data.dart';
import '../../../community/presentation/screens/community_shared.dart';
import '../../../home/presentation/data/home_builder_assets.dart';
import '../../../merchant/presentation/data/merchant_center_data.dart';
import '../../../profile/presentation/data/profile_data.dart';
import '../../../services/presentation/screens/services_screen.dart';
import '../../../store/presentation/data/store_data.dart';
import '../../../store/presentation/screens/order_tracking_screen.dart';
import '../../../creator_center/presentation/data/creator_center_data.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _serviceSuggestions = <String>[
    'منسقي المناسبات',
    'الميكب أرتست',
    'مراكز التجميل',
    'صالونات التجميل',
    'مصوري الزفاف',
  ];

  late final TextEditingController _controller;
  String _selectedSection = 'الكل';
  String _selectedSort = 'الأقرب';
  bool _mediaOnly = false;
  bool _favoritesFirst = false;

  String get _query => _controller.text.trim();

  List<String> get _availableSections {
    final sections = _allResults
        .map((item) => item.section)
        .toSet()
        .toList(growable: false);
    return ['الكل', ...sections];
  }

  List<_SearchResult> get _results {
    final query = _query.toLowerCase();
    final source = query.isEmpty ? _defaultSuggestions : _allResults;

    final filtered = source
        .where((item) {
          final matchesSection = _selectedSection == 'الكل'
              ? true
              : item.section == _selectedSection;
          final matchesMedia = !_mediaOnly
              ? true
              : item.section == 'الفيديو' ||
                    item.section == 'المجتمع' ||
                    item.section == 'صناع المحتوى';
          final matchesQuery = query.isEmpty
              ? true
              : item.title.toLowerCase().contains(query) ||
                    item.subtitle.toLowerCase().contains(query) ||
                    item.section.toLowerCase().contains(query);
          return matchesSection && matchesMedia && matchesQuery;
        })
        .toList(growable: false);

    filtered.sort((a, b) {
      if (_favoritesFirst && a.section != b.section) {
        final aPriority = a.section == 'صناع المحتوى' ? 0 : 1;
        final bPriority = b.section == 'صناع المحتوى' ? 0 : 1;
        return aPriority.compareTo(bPriority);
      }
      if (_selectedSort == 'الأحدث') {
        return b.section.compareTo(a.section);
      }
      if (_selectedSort == 'الأكثر صلة') {
        return a.title.length.compareTo(b.title.length);
      }
      return 0;
    });
    return filtered;
  }

  List<_SearchResult> get _defaultSuggestions {
    return [
      _SearchResult(
        title: communityCreatorProfile.name,
        subtitle: communityCreatorProfile.role,
        section: 'صناع المحتوى',
        imagePath: communityCreatorProfile.avatarPath,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.communityCreator,
          arguments: communityCreatorProfile,
        ),
      ),
      ...storeProducts
          .take(3)
          .map(
            (product) => _SearchResult(
              title: product.title,
              subtitle: product.category,
              section: 'المتجر',
              imagePath: product.imagePath,
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.storeProduct, arguments: product),
            ),
          ),
      ...communityFeedPosts
          .take(2)
          .map(
            (post) => _SearchResult(
              title: post.author,
              subtitle: post.content,
              section: 'المجتمع',
              imagePath: post.avatarPath,
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.communityPostDetails,
                arguments: CommunityPostDetailsArgs(post: post),
              ),
            ),
          ),
      ..._serviceSuggestions
          .take(2)
          .map(
            (service) => _SearchResult(
              title: service,
              subtitle: 'نتائج من الخدمات',
              section: 'الخدمات',
              icon: Icons.grid_view_rounded,
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.services,
                arguments: ServicesScreenArgs(
                  initialCategory: service,
                  openProvidersDirectly: true,
                ),
              ),
            ),
          ),
      _SearchResult(
        title: 'مركز الطلبات',
        subtitle: 'إدارة طلبات وخدمات التاجر',
        section: 'الأعمال',
        icon: Icons.edit_note_rounded,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.merchantCenter,
          arguments: const MerchantCenterArgs(),
        ),
      ),
      _SearchResult(
        title: 'المحفظة',
        subtitle: 'الرصيد والتحويلات ونقاط سومي',
        section: 'الحساب',
        icon: Icons.account_balance_wallet_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.wallet),
      ),
      _SearchResult(
        title: 'مركز المبدعين',
        subtitle: 'حساب صانع المحتوى والنقاط',
        section: 'الحساب',
        icon: Icons.workspace_premium_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.creatorCenter),
      ),
    ];
  }

  List<_SearchResult> get _allResults {
    return [
      ..._serviceSuggestions.map(
        (service) => _SearchResult(
          title: service,
          subtitle: 'نتائج من الخدمات',
          section: 'الخدمات',
          icon: Icons.grid_view_rounded,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.services,
            arguments: ServicesScreenArgs(
              initialCategory: service,
              openProvidersDirectly: true,
            ),
          ),
        ),
      ),
      ...storeCollections.map(
        (collection) => _SearchResult(
          title: collection.title,
          subtitle: collection.subtitle,
          section: 'عروض المتجر',
          imagePath: collection.imagePath,
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.search, arguments: collection.title),
        ),
      ),
      ...storeCategories.map(
        (category) => _SearchResult(
          title: category.title,
          subtitle: 'تصفح منتجات هذا القسم',
          section: 'فئات المتجر',
          imagePath: category.imagePath,
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.search, arguments: category.title),
        ),
      ),
      ...storeProducts.map(
        (product) => _SearchResult(
          title: product.title,
          subtitle: product.category,
          section: 'المتجر',
          imagePath: product.imagePath,
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.storeProduct, arguments: product),
        ),
      ),
      ...communityFeedPosts.map(
        (post) => _SearchResult(
          title: post.author,
          subtitle: post.content,
          section: 'المجتمع',
          imagePath: post.avatarPath,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.communityPostDetails,
            arguments: CommunityPostDetailsArgs(post: post),
          ),
        ),
      ),
      _SearchResult(
        title: communityCreatorProfile.name,
        subtitle: communityCreatorProfile.role,
        section: 'صناع المحتوى',
        imagePath: communityCreatorProfile.avatarPath,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.communityCreator,
          arguments: communityCreatorProfile,
        ),
      ),
      _SearchResult(
        title: communityDefaultTopic.title,
        subtitle: '${communityDefaultTopic.postsCount} منشور',
        section: 'الاهتمامات',
        imagePath: CommunityBuilderAssets.topicTagIcon,
        onTap: () => Navigator.of(
          context,
        ).pushNamed(AppRoutes.communityTopic, arguments: communityDefaultTopic),
      ),
      _SearchResult(
        title: 'المدونة',
        subtitle: 'نصائح وحيل من المجتمع',
        section: 'المجتمع',
        icon: Icons.menu_book_rounded,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.communityTips),
      ),
      _SearchResult(
        title: 'مركز الطلبات',
        subtitle: 'إدارة طلبات وخدمات التاجر',
        section: 'الأعمال',
        icon: Icons.edit_note_rounded,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.merchantCenter,
          arguments: const MerchantCenterArgs(),
        ),
      ),
      _SearchResult(
        title: 'خدمات التاجر',
        subtitle: 'التحكم في الخدمات المنشورة',
        section: 'الأعمال',
        icon: Icons.work_outline_rounded,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.merchantCenter,
          arguments: const MerchantCenterArgs(
            initialTab: MerchantCenterTab.services,
          ),
        ),
      ),
      _SearchResult(
        title: 'الفيديو',
        subtitle: 'مكتبة الفيديوهات والريلز',
        section: 'الفيديو',
        icon: Icons.play_circle_outline_rounded,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.communityVideo),
      ),
      _SearchResult(
        title: 'صناع المحتوى الأشهر',
        subtitle: 'قائمة الحسابات الأكثر متابعة',
        section: 'الفيديو',
        icon: Icons.groups_2_outlined,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.communityVideoCreators),
      ),
      _SearchResult(
        title: 'الملف الشخصي',
        subtitle: 'إدارة الحساب والمنشورات',
        section: 'الحساب',
        imagePath: HomeBuilderAssets.avatar,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
      ),
      _SearchResult(
        title: 'المحفظة',
        subtitle: 'الرصيد والتحويلات ونقاط التحديات',
        section: 'الحساب',
        icon: Icons.account_balance_wallet_outlined,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.wallet,
          arguments: const WalletScreenArgs(initialFilter: 'الكل'),
        ),
      ),
      _SearchResult(
        title: 'بطاقات الخصم',
        subtitle: 'العروض والأكواد والبطاقات',
        section: 'الحساب',
        icon: Icons.discount_outlined,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.discountCard,
          arguments: const DiscountCardScreenArgs(initialCode: 'SUMI25'),
        ),
      ),
      _SearchResult(
        title: 'مركز المساعدة',
        subtitle: 'الدعم السريع والأسئلة الشائعة',
        section: 'الحساب',
        icon: Icons.support_agent_rounded,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.helpCenter,
          arguments: HelpCenterScreenArgs(
            initialCategory: _query.contains('طلب') ? 'الطلبات' : 'الدعم',
            initialQuery: _query,
          ),
        ),
      ),
      _SearchResult(
        title: 'مركز المبدعين',
        subtitle: 'إدارة حساب صانع المحتوى',
        section: 'الحساب',
        icon: Icons.workspace_premium_outlined,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.creatorCenter,
          arguments: const CreatorCenterScreenArgs(
            highlightedSection: CreatorCenterSection.account,
          ),
        ),
      ),
      _SearchResult(
        title: 'نقاط التحديات',
        subtitle: 'الرصيد والنقاط والمكافآت',
        section: 'الحساب',
        icon: Icons.stars_rounded,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.creatorPoints),
      ),
      _SearchResult(
        title: 'شارك واربح',
        subtitle: 'دعوات الأصدقاء ومكافآت المشاركة',
        section: 'الحساب',
        icon: Icons.campaign_outlined,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.creatorShareWin,
          arguments: const CreatorShareWinScreenArgs(
            sourceLabel: 'البحث',
            highlightPointsShortcut: true,
          ),
        ),
      ),
      _SearchResult(
        title: 'الإشعارات',
        subtitle: 'التحديثات والتنبيهات الجديدة',
        section: 'الحساب',
        icon: Icons.notifications_none_rounded,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
      ),
      _SearchResult(
        title: 'الوظائف',
        subtitle: 'فرص العمل المناسبة لك',
        section: 'الوظائف',
        icon: Icons.work_outline_rounded,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.jobs),
      ),
      _SearchResult(
        title: 'الحجوزات',
        subtitle: 'العروض والأقرب إليك',
        section: 'الحجوزات',
        icon: Icons.calendar_month_outlined,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.booking),
      ),
      _SearchResult(
        title: 'حجز خدمة',
        subtitle: 'اختيار مقدم خدمة وتأكيد الموعد',
        section: 'الحجوزات',
        icon: Icons.event_available_outlined,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.bookService,
          arguments: BookServiceArgs(provider: bookingProviders.first),
        ),
      ),
      _SearchResult(
        title: 'تتبع الطلبات',
        subtitle: 'مراحل التوصيل وحالة الطلب الحالي',
        section: 'الطلبات',
        icon: Icons.local_shipping_outlined,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.orderTracking,
          arguments: const OrderTrackingArgs(),
        ),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery)
      ..addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleTextChanged)
      ..dispose();
    super.dispose();
  }

  void _handleTextChanged() => setState(() {});

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<_SearchFilterState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SearchFilterSheet(
        selectedSort: _selectedSort,
        mediaOnly: _mediaOnly,
        favoritesFirst: _favoritesFirst,
      ),
    );

    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _selectedSort = result.selectedSort;
      _mediaOnly = result.mediaOnly;
      _favoritesFirst = result.favoritesFirst;
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const CommunityBottomNavigation(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  const CommunityBackButton(),
                  const SizedBox(width: 8),
                  CommunityCircleActionButton(
                    onTap: _openFilters,
                    size: 40,
                    backgroundColor: Colors.white,
                    child: const Icon(
                      Icons.tune_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _controller.clear,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.placeholder,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              autofocus: true,
                              textAlign: TextAlign.right,
                              decoration: const InputDecoration(
                                hintText: 'ابحثي عن خدمة، منتج أو منشور',
                                hintStyle: TextStyle(
                                  color: AppColors.textSoft,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                                border: InputBorder.none,
                                isCollapsed: true,
                              ),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.title,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 12),
                            child: SvgPicture.asset(
                              HomeBuilderSvgs.search,
                              width: 18,
                              height: 18,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFFC2CDD6),
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Row(
                children: [
                  Text(
                    _query.isEmpty ? 'اقتراحات سريعة' : 'نتائج البحث',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  if (_query.isNotEmpty)
                    Text(
                      '${results.length} نتيجة',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                scrollDirection: Axis.horizontal,
                reverse: false,
                itemCount: _availableSections.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final section = _availableSections[index];
                  final isSelected = _selectedSection == section;
                  return ChoiceChip(
                    label: Text(section),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _selectedSection = section;
                      });
                    },
                    labelStyle: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(
                          color: isSelected ? Colors.white : AppColors.title,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                    backgroundColor: const Color(0xFFF6F7FB),
                    selectedColor: AppColors.primary,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: const VisualDensity(
                      horizontal: -2,
                      vertical: -2,
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 52,
                              color: AppColors.textSoft,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'لا توجد نتائج مطابقة',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: AppColors.title,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'جرّبي كلمة أخرى أو ابحثي باسم الخدمة أو المنتج.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 108),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        return InkWell(
                          onTap: item.onTap,
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFF1F3F9),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primarySurface,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              item.section,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: AppColors.primary,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          const Spacer(),
                                          Flexible(
                                            child: Text(
                                              item.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.right,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: AppColors.title,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        item.subtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.right,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: AppColors.textMuted,
                                              fontSize: 12,
                                              height: 1.45,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                _SearchResultAvatar(item: item),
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
    );
  }
}

class _SearchFilterState {
  const _SearchFilterState({
    required this.selectedSort,
    required this.mediaOnly,
    required this.favoritesFirst,
  });

  final String selectedSort;
  final bool mediaOnly;
  final bool favoritesFirst;
}

class _SearchFilterSheet extends StatefulWidget {
  const _SearchFilterSheet({
    required this.selectedSort,
    required this.mediaOnly,
    required this.favoritesFirst,
  });

  final String selectedSort;
  final bool mediaOnly;
  final bool favoritesFirst;

  @override
  State<_SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<_SearchFilterSheet> {
  static const _sortChoices = ['الأقرب', 'الأحدث', 'الأكثر صلة'];

  late String _selectedSort;
  late bool _mediaOnly;
  late bool _favoritesFirst;

  @override
  void initState() {
    super.initState();
    _selectedSort = widget.selectedSort;
    _mediaOnly = widget.mediaOnly;
    _favoritesFirst = widget.favoritesFirst;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'فلترة البحث',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'ترتيب النتائج',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.start,
              spacing: 8,
              runSpacing: 8,
              children: _sortChoices
                  .map((choice) {
                    final isSelected = choice == _selectedSort;
                    return ChoiceChip(
                      label: Text(choice),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedSort = choice),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.title,
                        fontWeight: FontWeight.w700,
                      ),
                      selectedColor: AppColors.primary,
                    );
                  })
                  .toList(growable: false),
            ),
            const SizedBox(height: 18),
            SwitchListTile.adaptive(
              value: _mediaOnly,
              onChanged: (value) => setState(() => _mediaOnly = value),
              title: const Text('نتائج الفيديو والمجتمع فقط'),
              activeThumbColor: AppColors.primary,
            ),
            SwitchListTile.adaptive(
              value: _favoritesFirst,
              onChanged: (value) => setState(() => _favoritesFirst = value),
              title: const Text('إظهار صناع المحتوى أولاً'),
              activeThumbColor: AppColors.primary,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(
                _SearchFilterState(
                  selectedSort: _selectedSort,
                  mediaOnly: _mediaOnly,
                  favoritesFirst: _favoritesFirst,
                ),
              ),
              child: const Text('تطبيق الفلاتر'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultAvatar extends StatelessWidget {
  const _SearchResultAvatar({required this.item});

  final _SearchResult item;

  @override
  Widget build(BuildContext context) {
    if (item.imagePath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          item.imagePath!,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: Alignment.center,
      child: Icon(item.icon, size: 22, color: AppColors.primary),
    );
  }
}

class _SearchResult {
  const _SearchResult({
    required this.title,
    required this.subtitle,
    required this.section,
    required this.onTap,
    this.imagePath,
    this.icon = Icons.search_rounded,
  });

  final String title;
  final String subtitle;
  final String section;
  final VoidCallback onTap;
  final String? imagePath;
  final IconData icon;
}
