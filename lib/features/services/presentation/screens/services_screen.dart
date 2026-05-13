import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../booking/presentation/data/booking_data.dart';
import '../../../community/presentation/screens/community_shared.dart';
import '../../../home/presentation/data/home_builder_assets.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    super.key,
    this.initialCategory,
    this.openProvidersDirectly = false,
  });

  final String? initialCategory;
  final bool openProvidersDirectly;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class ServicesScreenArgs {
  const ServicesScreenArgs({
    this.initialCategory,
    this.openProvidersDirectly = false,
  });

  final String? initialCategory;
  final bool openProvidersDirectly;
}

class _ServicesScreenState extends State<ServicesScreen> {
  static const _providerFilters = <String>[
    'الكل',
    'صالونات التجميل',
    'مراكز التجميل',
    'الميكب أرتست',
    'تسويق',
  ];

  static const _serviceCategories = <_ServiceCategory>[
    _ServiceCategory(
      title: 'منسقي المناسبات',
      iconAsset: HomeBuilderSvgs.serviceEvents,
    ),
    _ServiceCategory(
      title: 'الميكب أرتست',
      iconAsset: HomeBuilderSvgs.serviceMakeup,
      providerFilter: 'الميكب أرتست',
    ),
    _ServiceCategory(
      title: 'مراكز التجميل',
      iconAsset: HomeBuilderSvgs.serviceCenters,
      providerFilter: 'مراكز التجميل',
    ),
    _ServiceCategory(
      title: 'صالونات التجميل',
      imagePath: 'assets/images/services/service_salon.png',
      imageWidth: 50,
      imageHeight: 54,
      providerFilter: 'صالونات التجميل',
    ),
    _ServiceCategory(
      title: 'الخياطة والأزياء',
      imagePath: 'assets/images/services/service_sewing.png',
      imageWidth: 58,
      imageHeight: 43,
    ),
    _ServiceCategory(
      title: 'الميكب أرتست',
      iconAsset: HomeBuilderSvgs.serviceMakeupAlt,
      providerFilter: 'الميكب أرتست',
    ),
    _ServiceCategory(
      title: 'مراكز التجميل',
      iconAsset: HomeBuilderSvgs.serviceCentersAlt,
      providerFilter: 'مراكز التجميل',
    ),
    _ServiceCategory(
      title: 'مصوري الزفاف',
      iconAsset: HomeBuilderSvgs.servicePhotography,
    ),
  ];

  static const _providers = <_ProviderItem>[
    _ProviderItem(
      title: 'مركز اللوزه النسائي في الرياض',
      description:
          'يقدم الصالون مجموعة من الخدمات التي تحتاجها كل أنثى منها الباديكير والمناكير والحمام المغربي والمكياج.',
      location: 'العليا , الرياض',
      distance: '16.5 كم',
      tag: 'العناية بالشعر',
      isOpen: true,
      isFeatured: true,
      category: 'صالونات التجميل',
      imagePath: 'assets/images/services/provider_louza.png',
      rating: '5.0',
    ),
    _ProviderItem(
      title: 'صالون منال نجد الايطالي',
      description:
          'يقدم الصالون مجموعة من الخدمات التي تحتاجها كل أنثى منها الباديكير والمناكير والحمام المغربي والمكياج.',
      location: 'العليا , الرياض',
      distance: '16.5 كم',
      tag: 'العناية بالشعر',
      isOpen: false,
      category: 'صالونات التجميل',
      imagePath: 'assets/images/services/provider_manal_closed.png',
      rating: '5.0',
    ),
    _ProviderItem(
      title: 'صالون منال نجد الايطالي',
      description:
          'يقدم الصالون مجموعة من الخدمات التي تحتاجها كل أنثى منها الباديكير والمناكير والحمام المغربي والمكياج.',
      location: 'العليا , الرياض',
      distance: '16.5 كم',
      tag: 'العناية بالشعر',
      isOpen: true,
      category: 'الميكب أرتست',
      imagePath: 'assets/images/services/provider_manal.png',
      rating: '5.0',
    ),
    _ProviderItem(
      title: 'مركز الاميرة العربي',
      description:
          'يقدم الصالون مجموعة من الخدمات التي تحتاجها كل أنثى منها الباديكير والمناكير والحمام المغربي والمكياج.',
      location: 'العليا , الرياض',
      distance: '16.5 كم',
      tag: 'العناية بالشعر',
      isOpen: true,
      category: 'مراكز التجميل',
      imagePath: 'assets/images/services/provider_princess.png',
      rating: '5.0',
    ),
    _ProviderItem(
      title: 'مركز نجد الجميل',
      description:
          'خدمات تسويق وإعلانات للمشاريع النسائية مع باقات تناسب حملات الإطلاق والعروض.',
      location: 'العليا , الرياض',
      distance: '12.7 كم',
      tag: 'تسويق',
      isOpen: true,
      category: 'تسويق',
      imagePath: 'assets/images/services/provider_louza_alt.png',
      rating: '4.9',
    ),
    _ProviderItem(
      title: 'مركز الاميرة العربي',
      description:
          'خدمات متكاملة للعناية بالبشرة والجلسات المنزلية مع فريق معتمد.',
      location: 'العليا , الرياض',
      distance: '11.8 كم',
      tag: 'العناية بالبشرة',
      isOpen: true,
      category: 'مراكز التجميل',
      imagePath: 'assets/images/services/provider_princess_alt.png',
      rating: '4.9',
    ),
  ];

  bool _showProviders = false;
  String _selectedFilter = 'الكل';

  @override
  void initState() {
    super.initState();
    final initialCategory = widget.initialCategory;
    if (widget.openProvidersDirectly || initialCategory != null) {
      _showProviders = true;
      _selectedFilter =
          initialCategory != null && _providerFilters.contains(initialCategory)
          ? initialCategory
          : 'الكل';
    }
  }

  List<_ProviderItem> get _visibleProviders {
    if (_selectedFilter == 'الكل') {
      return _providers;
    }
    return _providers
        .where((provider) => provider.category == _selectedFilter)
        .toList(growable: false);
  }

  void _openProviders(_ServiceCategory category) {
    setState(() {
      _showProviders = true;
      final filter = category.providerFilter ?? category.title;
      _selectedFilter = _providerFilters.contains(filter) ? filter : 'الكل';
    });
  }

  void _backToCategories() {
    setState(() {
      _showProviders = false;
      _selectedFilter = 'الكل';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: const CommunityBottomNavigation(
          currentTab: CommunityNavTab.services,
        ),
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _showProviders
                ? _ProvidersView(
                    key: const ValueKey('providers'),
                    selectedFilter: _selectedFilter,
                    providers: _visibleProviders,
                    filters: _providerFilters,
                    onBackPressed: _backToCategories,
                    onFilterSelected: (value) {
                      setState(() {
                        _selectedFilter = value;
                      });
                    },
                  )
                : _CategoriesView(
                    key: const ValueKey('categories'),
                    categories: _serviceCategories,
                    onServiceTap: _openProviders,
                  ),
          ),
        ),
      ),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView({
    required this.categories,
    required this.onServiceTap,
    super.key,
  });

  final List<_ServiceCategory> categories;
  final ValueChanged<_ServiceCategory> onServiceTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ServicesSearchField(
            hintText: 'ابحث بالاسم او التخصص',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.search),
          ),
          const SizedBox(height: 34),
          Text(
            '🎀  خدمات سومي',
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              mainAxisExtent: 104,
            ),
            itemBuilder: (context, index) {
              final item = categories[index];
              return _ServiceCategoryCard(
                item: item,
                onTap: () => onServiceTap(item),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProvidersView extends StatelessWidget {
  const _ProvidersView({
    required this.selectedFilter,
    required this.providers,
    required this.filters,
    required this.onBackPressed,
    required this.onFilterSelected,
    super.key,
  });

  final String selectedFilter;
  final List<_ProviderItem> providers;
  final List<String> filters;
  final VoidCallback onBackPressed;
  final ValueChanged<String> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            textDirection: TextDirection.ltr,
            children: [
              Expanded(
                child: _ServicesSearchField(
                  hintText: 'ابحثي عن الخدمة المناسبة',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.search),
                ),
              ),
              const SizedBox(width: 8),
              _ServicesBackCircle(onTap: onBackPressed),
            ],
          ),
          const SizedBox(height: 34),
          Row(
            children: [
              Text(
                '🌟 مقدمي الخدمات',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'الاقرب لك',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.39,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.navigation_rounded,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 7),
          _ProviderFilterStrip(
            filters: filters,
            selectedFilter: selectedFilter,
            onFilterSelected: onFilterSelected,
          ),
          const SizedBox(height: 24),
          if (providers.isEmpty)
            const _EmptyProvidersState()
          else
            ...providers.map(
              (provider) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _ProviderCard(
                  item: provider,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.bookService,
                    arguments: BookServiceArgs(
                      provider: _mapProvider(provider),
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

class _ServicesSearchField extends StatelessWidget {
  const _ServicesSearchField({required this.hintText, required this.onTap});

  final String hintText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            const Icon(
              Icons.search_rounded,
              color: Color(0xFF4A5E6D),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hintText,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.placeholder,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.filter_list_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesBackCircle extends StatelessWidget {
  const _ServicesBackCircle({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(60),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(
          Icons.arrow_forward_rounded,
          color: AppColors.title,
          size: 24,
        ),
      ),
    );
  }
}

class _ServiceCategoryCard extends StatelessWidget {
  const _ServiceCategoryCard({required this.item, required this.onTap});

  final _ServiceCategory item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 74,
            height: 75,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: item.iconAsset != null
                ? SvgPicture.asset(
                    item.iconAsset!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.contain,
                  )
                : Image.asset(
                    item.imagePath!,
                    width: item.imageWidth,
                    height: item.imageHeight,
                    fit: BoxFit.contain,
                  ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 21,
            child: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF353A62),
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderFilterStrip extends StatelessWidget {
  const _ProviderFilterStrip({
    required this.filters,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final List<String> filters;
  final String selectedFilter;
  final ValueChanged<String> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final filter = filters[index];
            final isSelected = filter == selectedFilter;
            return InkWell(
              onTap: () => onFilterSelected(filter),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isSelected
                      ? null
                      : Border.all(color: AppColors.border),
                ),
                child: Text(
                  filter,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isSelected ? Colors.white : AppColors.textMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.39,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({required this.item, required this.onTap});

  final _ProviderItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final imageWidth = constraints.maxWidth >= 360
                  ? 178.0
                  : constraints.maxWidth * 0.45;
              return Row(
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _ProviderInfo(item: item)),
                  const SizedBox(width: 16),
                  _ProviderImage(item: item, width: imageWidth, height: 110),
                ],
              );
            },
          ),
          if (item.isFeatured)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 49,
                height: 18,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(11),
                  ),
                  gradient: LinearGradient(
                    colors: [Color(0xFFFEBB69), Color(0xFFF68801)],
                  ),
                ),
                child: Text(
                  'مميز',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProviderInfo extends StatelessWidget {
  const _ProviderInfo({required this.item});

  final _ProviderItem item;

  @override
  Widget build(BuildContext context) {
    final statusColor = item.isOpen
        ? const Color(0xFF1AB385)
        : const Color(0xFFE32B3D);
    final statusIcon = item.isOpen
        ? Icons.schedule_rounded
        : Icons.bedtime_outlined;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          height: 29,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 26,
          child: Text(
            item.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSoft,
              fontSize: 8,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Wrap(
          alignment: WrapAlignment.end,
          runSpacing: 4,
          spacing: 5,
          children: [
            _ProviderStatusChip(
              label: item.isOpen ? 'مفتوح الان' : 'مغلق الان',
              icon: statusIcon,
              color: statusColor,
            ),
            _ProviderLocationChip(label: item.location),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          textDirection: TextDirection.ltr,
          children: [
            _NearestLabel(distance: item.distance),
            const Spacer(),
            _ProviderTag(label: item.tag),
          ],
        ),
      ],
    );
  }
}

class _ProviderImage extends StatelessWidget {
  const _ProviderImage({
    required this.item,
    required this.width,
    required this.height,
  });

  final _ProviderItem item;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              item.imagePath,
              width: width,
              height: height,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            left: 9,
            bottom: 9,
            child: Container(
              width: 41,
              height: 17,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.warningBackground,
                borderRadius: BorderRadius.circular(48),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.rating,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF313131),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(
                    Icons.star_rounded,
                    color: AppColors.accentOrange,
                    size: 10,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderStatusChip extends StatelessWidget {
  const _ProviderStatusChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            height: 1,
          ),
        ),
        const SizedBox(width: 4),
        Icon(icon, color: color, size: 13),
      ],
    );
  }
}

class _ProviderLocationChip extends StatelessWidget {
  const _ProviderLocationChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            height: 1,
          ),
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.location_on_outlined,
          color: AppColors.primary,
          size: 13,
        ),
      ],
    );
  }
}

class _NearestLabel extends StatelessWidget {
  const _NearestLabel({required this.distance});

  final String distance;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          distance,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            fontSize: 8,
            fontWeight: FontWeight.w500,
            height: 1.39,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'الاقرب لك',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
            fontSize: 8,
            fontWeight: FontWeight.w500,
            height: 1.39,
          ),
        ),
      ],
    );
  }
}

class _ProviderTag extends StatelessWidget {
  const _ProviderTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.primary,
          fontSize: 8,
          fontWeight: FontWeight.w500,
          height: 1,
        ),
      ),
    );
  }
}

class _EmptyProvidersState extends StatelessWidget {
  const _EmptyProvidersState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        'لا توجد خدمات مطابقة لهذا التصنيف الآن',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textMuted,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

BookingProvider _mapProvider(_ProviderItem item) {
  return BookingProvider(
    title: item.title,
    description: item.description,
    location: item.location,
    distance: item.distance,
    tag: item.tag,
    isOpen: item.isOpen,
    category: item.category,
    imagePath: item.imagePath,
    rating: item.rating,
    isFeatured: item.isFeatured,
  );
}

class _ServiceCategory {
  const _ServiceCategory({
    required this.title,
    this.iconAsset,
    this.imagePath,
    this.imageWidth = 50,
    this.imageHeight = 50,
    this.providerFilter,
  }) : assert(iconAsset != null || imagePath != null);

  final String title;
  final String? iconAsset;
  final String? imagePath;
  final double imageWidth;
  final double imageHeight;
  final String? providerFilter;
}

class _ProviderItem {
  const _ProviderItem({
    required this.title,
    required this.description,
    required this.location,
    required this.distance,
    required this.tag,
    required this.isOpen,
    required this.category,
    required this.imagePath,
    required this.rating,
    this.isFeatured = false,
  });

  final String title;
  final String description;
  final String location;
  final String distance;
  final String tag;
  final bool isOpen;
  final String category;
  final String imagePath;
  final String rating;
  final bool isFeatured;
}
