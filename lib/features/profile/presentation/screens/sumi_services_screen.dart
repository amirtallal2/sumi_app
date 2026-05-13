import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';

enum SumiServicesTab { services, orders }

class SumiServicesScreenArgs {
  const SumiServicesScreenArgs({this.initialTab = SumiServicesTab.services});

  final SumiServicesTab initialTab;
}

class SumiServicesScreen extends StatefulWidget {
  const SumiServicesScreen({
    super.key,
    this.initialTab = SumiServicesTab.services,
  });

  final SumiServicesTab initialTab;

  @override
  State<SumiServicesScreen> createState() => _SumiServicesScreenState();
}

class _SumiServicesScreenState extends State<SumiServicesScreen> {
  late SumiServicesTab _tab;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _searchController = TextEditingController()
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_SumiServiceItem> get _visibleServices {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      return _sumiServices;
    }
    return _sumiServices
        .where(
          (item) =>
              item.title.contains(query) ||
              item.subtitle.contains(query) ||
              item.tags.any((tag) => tag.contains(query)),
        )
        .toList(growable: false);
  }

  List<_SumiServiceOrder> get _visibleOrders {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      return _sumiServiceOrders;
    }
    return _sumiServiceOrders
        .where(
          (order) =>
              order.clientName.contains(query) ||
              order.type.contains(query) ||
              order.city.contains(query) ||
              order.orderId.contains(query) ||
              order.status.label.contains(query),
        )
        .toList(growable: false);
  }

  void _openService(_SumiServiceItem service) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SumiServiceDetailsScreen(service: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOrders = _tab == SumiServicesTab.orders;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: _SumiServicesTopBar(
                    controller: _searchController,
                    hint: isOrders ? 'بحث عن طلب' : 'بحث عن خدمة',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(height: 27),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _SumiFigmaTabs(
                    selected: _tab,
                    onChanged: (tab) {
                      setState(() {
                        _tab = tab;
                        _searchController.clear();
                      });
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: isOrders
                        ? _SumiOrdersView(
                            key: const ValueKey('orders'),
                            orders: _visibleOrders,
                          )
                        : _SumiServicesListView(
                            key: const ValueKey('services'),
                            services: _visibleServices,
                            onOpenService: _openService,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SumiServiceDetailsScreen extends StatelessWidget {
  const _SumiServiceDetailsScreen({required this.service});

  final _SumiServiceItem service;

  void _openRequest(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SumiServiceRequestScreen(service: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: _SumiBottomAction(
          label: 'تقديم الطلب',
          onPressed: () => _openRequest(context),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 13, 24, 28),
            children: [
              _SumiServicesHeader(
                title: 'تفاصيل الخدمة',
                compact: true,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 22),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  service.heroImage,
                  height: 246,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                service.title,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                service.longDescription,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  height: 1.75,
                ),
              ),
              const SizedBox(height: 22),
              _DetailsSection(
                title: 'تفاصيل الخدمة',
                children: service.details
                    .map(
                      (detail) =>
                          _BulletText(text: detail, color: service.color),
                    )
                    .toList(growable: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SumiServiceRequestScreen extends StatefulWidget {
  const _SumiServiceRequestScreen({required this.service});

  final _SumiServiceItem service;

  @override
  State<_SumiServiceRequestScreen> createState() =>
      _SumiServiceRequestScreenState();
}

class _SumiServiceRequestScreenState extends State<_SumiServiceRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneController;
  late final TextEditingController _detailsController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _detailsController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _SumiServiceSuccessSheet(
        onClose: () {
          Navigator.of(sheetContext).pop();
          Navigator.of(context).popUntil(
            (route) =>
                route.settings.name == AppRoutes.sumiServices || route.isFirst,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: _SumiBottomAction(
          label: 'دفع الخدمة والطلب',
          onPressed: _submit,
        ),
        body: SafeArea(
          bottom: false,
          child: Form(
            key: _formKey,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 13, 24, 28),
              children: [
                _SumiServicesHeader(
                  title: 'تأكيد الطلب',
                  compact: true,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 24),
                _RequestServiceSummary(service: service),
                const SizedBox(height: 24),
                _RequestTextField(
                  controller: _phoneController,
                  label: 'رقم الجوال للتواصل عن طريق الواتس اب',
                  hint: '05xxxxxxxx',
                  keyboardType: TextInputType.phone,
                  validator: (value) =>
                      value.trim().isEmpty ? 'اكتب رقم الجوال' : null,
                ),
                const SizedBox(height: 16),
                _RequestTextField(
                  controller: _detailsController,
                  label:
                      'وصف لتفاصيل الخدمات المطلوبة ليتم الإطلاع عليها قبل التواصل معكم لتقديم نتائج أفضل',
                  hint: 'اكتب تفاصيل الخدمة المطلوبة',
                  maxLines: 6,
                  validator: (value) =>
                      value.trim().isEmpty ? 'اكتب تفاصيل الطلب' : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SumiServicesHeader extends StatelessWidget {
  const _SumiServicesHeader({
    required this.title,
    required this.onBack,
    this.compact = false,
  });

  final String title;
  final VoidCallback onBack;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: compact ? 55 : 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            start: compact ? 0 : 24,
            top: compact ? 0 : 13,
            child: _HeaderCircleButton(
              asset: _SumiServiceAssets.backArrow,
              onTap: onBack,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
              height: 1.39,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.onTap,
    this.icon,
    this.asset,
    this.size = 55,
  }) : assert(icon != null || asset != null);

  final IconData? icon;
  final String? asset;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: asset == null
                ? Icon(icon, color: const Color(0xFF323F49), size: 24)
                : SvgPicture.asset(asset!, width: 24, height: 24),
          ),
        ),
      ),
    );
  }
}

class _SumiServicesTopBar extends StatelessWidget {
  const _SumiServicesTopBar({
    required this.controller,
    required this.hint,
    required this.onBack,
  });

  final TextEditingController controller;
  final String hint;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(
          child: SizedBox(
            height: 60,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: TextField(
                controller: controller,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.placeholder,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(14),
                    child: SvgPicture.asset(
                      _SumiServiceAssets.search,
                      width: 20,
                      height: 20,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _HeaderCircleButton(
          asset: _SumiServiceAssets.backArrow,
          onTap: onBack,
          size: 60,
        ),
      ],
    );
  }
}

class _SumiFigmaTabs extends StatelessWidget {
  const _SumiFigmaTabs({required this.selected, required this.onChanged});

  final SumiServicesTab selected;
  final ValueChanged<SumiServicesTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: _FigmaTabButton(
              label: selected == SumiServicesTab.orders
                  ? 'خدمات التاجر'
                  : 'خدمات سومي',
              iconAsset: _SumiServiceAssets.tabServices,
              selected: selected == SumiServicesTab.services,
              onTap: () => onChanged(SumiServicesTab.services),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _FigmaTabButton(
              label: 'مركز الطلبات',
              iconAsset: _SumiServiceAssets.tabOrders,
              selected: selected == SumiServicesTab.orders,
              onTap: () => onChanged(SumiServicesTab.orders),
            ),
          ),
        ],
      ),
    );
  }
}

class _FigmaTabButton extends StatelessWidget {
  const _FigmaTabButton({
    required this.label,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: selected ? AppColors.primary : const Color(0xFFC2CDD6),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  height: 1.25,
                  letterSpacing: -0.39,
                ),
              ),
              const SizedBox(width: 5),
              SvgPicture.asset(
                iconAsset,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(
                  selected ? AppColors.primary : const Color(0xFFC2CDD6),
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SumiServicesListView extends StatelessWidget {
  const _SumiServicesListView({
    super.key,
    required this.services,
    required this.onOpenService,
  });

  final List<_SumiServiceItem> services;
  final ValueChanged<_SumiServiceItem> onOpenService;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 34),
      children: [
        Text(
          'الخدمات',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
            fontSize: 18,
            height: 1.22,
          ),
        ),
        const SizedBox(height: 15),
        if (services.isEmpty)
          const _EmptyState(message: 'لا توجد خدمة مطابقة للبحث الآن.')
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: services.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 11,
              mainAxisSpacing: 22,
              mainAxisExtent: 136,
            ),
            itemBuilder: (context, index) {
              final service = services[index];
              return _SumiServiceGridTile(
                service: service,
                onTap: () => onOpenService(service),
              );
            },
          ),
      ],
    );
  }
}

class _SumiServiceGridTile extends StatelessWidget {
  const _SumiServiceGridTile({required this.service, required this.onTap});

  final _SumiServiceItem service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: SizedBox(
              width: double.infinity,
              height: 110,
              child: Center(
                child: SvgPicture.asset(
                  service.iconAsset,
                  width: 38,
                  height: 38,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 11),
        Text(
          service.title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w600,
            fontSize: 10,
            height: 1.25,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _SumiOrdersView extends StatelessWidget {
  const _SumiOrdersView({super.key, required this.orders});

  final List<_SumiServiceOrder> orders;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 34),
      children: [
        if (orders.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: _EmptyState(message: 'لا توجد طلبات مطابقة للبحث الآن.'),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.rtl,
              children: [
                _OrdersCustomerColumn(orders: orders),
                _OrdersTextColumn(
                  width: 115,
                  header: 'الطلبات',
                  values: orders.map((order) => order.orderId).toList(),
                  textColor: AppColors.title,
                  horizontalPadding: 24,
                ),
                _OrdersTextColumn(
                  width: 100,
                  header: 'النوع',
                  values: orders.map((order) => order.type).toList(),
                  textColor: AppColors.title,
                ),
                _OrdersTextColumn(
                  width: 122,
                  header: 'التاريخ',
                  values: orders.map((order) => order.date).toList(),
                  textColor: const Color(0xFF7891A4),
                ),
                _OrdersStatusColumn(orders: orders),
              ],
            ),
          ),
      ],
    );
  }
}

class _OrdersCustomerColumn extends StatelessWidget {
  const _OrdersCustomerColumn({required this.orders});

  final List<_SumiServiceOrder> orders;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 158,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _OrdersHeaderCell(width: 158, label: ''),
          ...orders.map(
            (order) => _OrdersBodyCell(
              width: 158,
              horizontalPadding: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          order.clientName,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                height: 1.25,
                                letterSpacing: -0.42,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.phone,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color:
                                    order.status == _SumiOrderStatus.newClient
                                    ? const Color(0xFF7891A4)
                                    : AppColors.title,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                                height: 1.25,
                                letterSpacing: -0.36,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ClipOval(
                    child: Image.asset(
                      _SumiServiceAssets.orderAvatar,
                      width: 32,
                      height: 32,
                      fit: BoxFit.cover,
                    ),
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

class _OrdersTextColumn extends StatelessWidget {
  const _OrdersTextColumn({
    required this.width,
    required this.header,
    required this.values,
    required this.textColor,
    this.horizontalPadding = 16,
  });

  final double width;
  final String header;
  final List<String> values;
  final Color textColor;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OrdersHeaderCell(width: width, label: header),
          ...values.map(
            (value) => _OrdersBodyCell(
              width: width,
              horizontalPadding: horizontalPadding,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    height: 1.25,
                    letterSpacing: -0.36,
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

class _OrdersStatusColumn extends StatelessWidget {
  const _OrdersStatusColumn({required this.orders});

  final List<_SumiServiceOrder> orders;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 98,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _OrdersHeaderCell(width: 98, label: 'حالة الطلب'),
          ...orders.map(
            (order) => _OrdersBodyCell(
              width: 98,
              horizontalPadding: 16,
              child: Center(child: _OrdersStatusBadge(status: order.status)),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersHeaderCell extends StatelessWidget {
  const _OrdersHeaderCell({required this.width, required this.label});

  final double width;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 47,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerRight,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFF3F4F6)),
          bottom: BorderSide(color: Color(0xFFF3F4F6)),
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.title,
          fontWeight: FontWeight.w800,
          fontSize: 12,
          height: 1.25,
          letterSpacing: -0.36,
        ),
      ),
    );
  }
}

class _OrdersBodyCell extends StatelessWidget {
  const _OrdersBodyCell({
    required this.width,
    required this.child,
    this.horizontalPadding = 16,
  });

  final double width;
  final Widget child;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 57.8,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: child,
    );
  }
}

class _OrdersStatusBadge extends StatelessWidget {
  const _OrdersStatusBadge({required this.status});

  final _SumiOrderStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: status.color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
          height: 1.25,
          letterSpacing: -0.36,
        ),
      ),
    );
  }
}

class _RequestServiceSummary extends StatelessWidget {
  const _RequestServiceSummary({required this.service});

  final _SumiServiceItem service;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(_SumiServiceAssets.webIcon, fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  service.title,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'وصف الخدمة : ${service.subtitle}',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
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

class _RequestTextField extends StatelessWidget {
  const _RequestTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.validator,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String value) validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          textAlign: TextAlign.right,
          validator: (value) => validator(value ?? ''),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSoft,
              height: 1.4,
            ),
            filled: true,
            fillColor: const Color(0xFFF8F9FB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.accentRed),
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailsSection extends StatelessWidget {
  const _DetailsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF4F4F4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _BulletText extends StatelessWidget {
  const _BulletText({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
                height: 1.7,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SumiBottomAction extends StatelessWidget {
  const _SumiBottomAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(24, 12, 24, 18),
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class _SumiServiceSuccessSheet extends StatelessWidget {
  const _SumiServiceSuccessSheet({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Image.asset(
                _SumiServiceAssets.success,
                width: 130,
                height: 130,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              Text(
                'هدية',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'تم طلب الخدمة',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF2B2F4E),
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'سوف يتم التواصل معك من خلال القسم المختص لإستكمال الطلب',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: onClose,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 58),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('موافق'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        message,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textMuted,
          height: 1.5,
        ),
      ),
    );
  }
}

abstract final class _SumiServiceAssets {
  static const webIcon = 'assets/images/profile/sumi_service_web.png';
  static const hero = 'assets/images/profile/sumi_service_detail_hero.png';
  static const success = 'assets/images/profile/sumi_service_success.png';
  static const orderAvatar =
      'assets/images/profile/sumi_service_order_avatar.png';
  static const backArrow = 'assets/svg/profile/sumi_service_back_arrow.svg';
  static const search = 'assets/svg/profile/sumi_service_search.svg';
  static const tabServices =
      'assets/svg/profile/sumi_service_tab_briefcase_alt.svg';
  static const tabOrders =
      'assets/svg/profile/sumi_service_tab_memo_pencil.svg';
  static const giftAlt = 'assets/svg/profile/sumi_service_gift_alt.svg';
  static const userGroup = 'assets/svg/profile/sumi_service_user_group.svg';
  static const bullseyeArrow =
      'assets/svg/profile/sumi_service_bullseye_arrow.svg';
  static const stars = 'assets/svg/profile/sumi_service_stars.svg';
  static const shop = 'assets/svg/profile/sumi_service_shop.svg';
  static const circleHeart = 'assets/svg/profile/sumi_service_circle_heart.svg';
  static const mailPencil = 'assets/svg/profile/sumi_service_mail_pencil.svg';
  static const userPen = 'assets/svg/profile/sumi_service_user_pen.svg';
  static const camera = 'assets/svg/profile/sumi_service_camera.svg';
  static const messageSquareDots =
      'assets/svg/profile/sumi_service_message_square_dots.svg';
}

class _SumiServiceItem {
  const _SumiServiceItem({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.color,
    required this.tags,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final Color color;
  final List<String> tags;
  final String heroImage = _SumiServiceAssets.hero;
  final String longDescription =
      'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى إضافة إلى زيادة عدد الحروف.';
  final List<String> details = const [
    'تصميمات موجهة للمستخدم : فهم متطلبات العمل وردود أفعال المستخدمين',
    'تجهيز تصور واضح للهوية البصرية وتجربة المستخدم',
    'متابعة الطلب مع القسم المختص حتى تسليم النتيجة',
  ];
}

class _SumiServiceOrder {
  const _SumiServiceOrder({
    required this.status,
    required this.clientName,
    required this.phone,
    required this.city,
    required this.date,
    required this.type,
    required this.orderId,
  });

  final _SumiOrderStatus status;
  final String clientName;
  final String phone;
  final String city;
  final String date;
  final String type;
  final String orderId;
}

enum _SumiOrderStatus {
  done('تم تنفيذ الطلب', Color(0xFF1ED29C), Color(0xFFDDFAF2)),
  review('جاري المراجعة', Color(0xFFFE991E), Color(0xFFFFEED9)),
  rejected('تم رفض الطلب', Color(0xFFE84E5D), Color(0xFFFADCDF)),
  newClient('عميل جديد', Color(0xFF1ED29C), Color(0xFFDDFAF2));

  const _SumiOrderStatus(this.label, this.color, this.background);

  final String label;
  final Color color;
  final Color background;
}

const _sumiServices = <_SumiServiceItem>[
  _SumiServiceItem(
    title: 'التسويق و الإعلانات',
    subtitle: 'حملات تسويقية لزيادة الوصول والمبيعات داخل سومي وخارجها',
    iconAsset: _SumiServiceAssets.bullseyeArrow,
    color: AppColors.primary,
    tags: ['تسويق', 'إعلانات'],
  ),
  _SumiServiceItem(
    title: 'خدمات المؤثرين',
    subtitle: 'ربط علامتك بمؤثرين مناسبين لجمهورك وحملتك',
    iconAsset: _SumiServiceAssets.userGroup,
    color: AppColors.primary,
    tags: ['مؤثرين', 'مبدعين'],
  ),
  _SumiServiceItem(
    title: 'نظام الإهداء',
    subtitle: 'حلول هدايا وقسائم مناسبة للعملاء والحملات الموسمية',
    iconAsset: _SumiServiceAssets.giftAlt,
    color: AppColors.primary,
    tags: ['هدايا', 'قسائم'],
  ),
  _SumiServiceItem(
    title: 'التسويق عبر UGC',
    subtitle: 'محتوى أصيل من صناع محتوى مناسب لمنتجك أو خدمتك',
    iconAsset: _SumiServiceAssets.circleHeart,
    color: AppColors.primary,
    tags: ['UGC', 'مؤثرين'],
  ),
  _SumiServiceItem(
    title: 'تجهيز المتجر',
    subtitle: 'إعداد واجهة المتجر، الأقسام، الصور، ووصف المنتجات',
    iconAsset: _SumiServiceAssets.shop,
    color: AppColors.primary,
    tags: ['متجر', 'تجهيز'],
  ),
  _SumiServiceItem(
    title: 'التصاميم الإبداعية',
    subtitle: 'تصاميم إعلانية وبصرية للحملات والعروض الخاصة',
    iconAsset: _SumiServiceAssets.stars,
    color: AppColors.primary,
    tags: ['تصميمات', 'إبداعي'],
  ),
  _SumiServiceItem(
    title: 'تصوير المنتجات',
    subtitle: 'جلسات تصوير بسيطة ومرتبة لعرض منتجاتك بشكل احترافي',
    iconAsset: _SumiServiceAssets.camera,
    color: AppColors.primary,
    tags: ['تصوير', 'منتجات'],
  ),
  _SumiServiceItem(
    title: 'إدارة الحسابات',
    subtitle: 'متابعة محتوى الحسابات وجدولة النشر وتحسين الحضور',
    iconAsset: _SumiServiceAssets.userPen,
    color: AppColors.primary,
    tags: ['حسابات', 'إدارة'],
  ),
  _SumiServiceItem(
    title: 'التسويق عبر SMS',
    subtitle: 'رسائل قصيرة موجهة للعروض والتنبيهات المهمة',
    iconAsset: _SumiServiceAssets.mailPencil,
    color: AppColors.primary,
    tags: ['SMS', 'رسائل'],
  ),
  _SumiServiceItem(
    title: 'التسويق عبر الاشعارات',
    subtitle: 'إشعارات تسويقية داخل التطبيق لتحفيز العودة والشراء',
    iconAsset: _SumiServiceAssets.messageSquareDots,
    color: AppColors.primary,
    tags: ['إشعارات', 'تسويق'],
  ),
];

const _sumiServiceOrders = <_SumiServiceOrder>[
  _SumiServiceOrder(
    status: _SumiOrderStatus.done,
    clientName: 'سالم التليدي',
    phone: '(301) 580-7410',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'تسويق',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.review,
    clientName: 'أيمن الحارثي',
    phone: '(267) 739-6240',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'تصميمات',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.rejected,
    clientName: 'سالم التليدي',
    phone: '(301) 580-7410',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'الاعلان',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.done,
    clientName: 'أيمن الحارثي',
    phone: '(267) 739-6240',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'خدمات ماليه',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.review,
    clientName: 'سالم التليدي',
    phone: '(301) 580-7410',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'تسويق',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.rejected,
    clientName: 'أيمن الحارثي',
    phone: '(267) 739-6240',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'تصميمات',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.done,
    clientName: 'سالم التليدي',
    phone: '(301) 580-7410',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'الاعلان',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.rejected,
    clientName: 'أيمن الحارثي',
    phone: '(267) 739-6240',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'خدمات ماليه',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.review,
    clientName: 'سالم التليدي',
    phone: '(301) 580-7410',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'تسويق',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.done,
    clientName: 'أيمن الحارثي',
    phone: '(267) 739-6240',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'تصميمات',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.rejected,
    clientName: 'سالم التليدي',
    phone: '(301) 580-7410',
    city: 'الرياض',
    date: '2024 / 1 /24',
    type: 'الاعلان',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.newClient,
    clientName: 'عميل جديد',
    phone: 'Dec 13, 2024 1:08 pm',
    city: 'الرياض',
    date: 'Dec 13, 2024 1:08 pm',
    type: 'خدمات ماليه',
    orderId: '4458144154',
  ),
  _SumiServiceOrder(
    status: _SumiOrderStatus.newClient,
    clientName: 'عميل جديد',
    phone: 'Dec 6, 2024 9:01 pm',
    city: 'الرياض',
    date: 'Dec 6, 2024 9:01 pm',
    type: 'الرياض',
    orderId: '4458144154',
  ),
];
