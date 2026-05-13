import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../booking/presentation/data/booking_data.dart';
import '../../../merchant/presentation/data/merchant_center_data.dart';
import '../../../store/presentation/screens/order_tracking_screen.dart';
import '../../../store/presentation/screens/store_message_screen.dart';

class MerchantCenterScreen extends StatefulWidget {
  const MerchantCenterScreen({
    super.key,
    this.initialTab = MerchantCenterTab.orders,
    this.initialQuery = '',
  });

  final MerchantCenterTab initialTab;
  final String initialQuery;

  @override
  State<MerchantCenterScreen> createState() => _MerchantCenterScreenState();
}

class _MerchantCenterScreenState extends State<MerchantCenterScreen> {
  late final TextEditingController _searchController;
  late MerchantCenterTab _currentTab;
  String _selectedOrderFilter = 'الكل';
  String _selectedServiceFilter = 'الكل';

  String get _query => _searchController.text.trim();

  List<MerchantOrderRecord> get _filteredOrders {
    return merchantOrders
        .where((order) {
          final matchesFilter = _selectedOrderFilter == 'الكل'
              ? true
              : order.status.label == _selectedOrderFilter;
          final matchesQuery = _query.isEmpty
              ? true
              : order.orderLabel.contains(_query) ||
                    order.category.contains(_query) ||
                    order.date.contains(_query) ||
                    order.status.label.contains(_query) ||
                    (order.customerName?.contains(_query) ?? false) ||
                    (order.customerPhone?.contains(_query) ?? false);
          return matchesFilter && matchesQuery;
        })
        .toList(growable: false);
  }

  List<MerchantServiceRecord> get _filteredServices {
    return merchantServices
        .where((service) {
          final matchesFilter = _selectedServiceFilter == 'الكل'
              ? true
              : (_selectedServiceFilter == 'المنشورة'
                    ? service.isPublished
                    : !service.isPublished);
          final matchesQuery = _query.isEmpty
              ? true
              : service.title.contains(_query) ||
                    service.subtitle.contains(_query) ||
                    service.category.contains(_query) ||
                    service.location.contains(_query) ||
                    service.statusLabel.contains(_query);
          return matchesFilter && matchesQuery;
        })
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    _searchController = TextEditingController(text: widget.initialQuery)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openOrderSheet(MerchantOrderRecord order) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x660D0C0C),
      builder: (sheetContext) {
        return _MerchantActionSheet(
          title: order.customerName ?? order.orderLabel,
          subtitle: order.customerPhone ?? order.category,
          status: order.status.label,
          onPrimaryTap: () {
            Navigator.of(sheetContext).pop();
            Navigator.of(context).pushNamed(
              AppRoutes.storeMessage,
              arguments: StoreMessageArgs(
                initialMessage:
                    'مرحبًا، أحتاج متابعة بخصوص الطلب ${order.orderLabel}.',
              ),
            );
          },
          onSecondaryTap: () {
            Navigator.of(sheetContext).pop();
            Navigator.of(context).pushNamed(
              AppRoutes.orderTracking,
              arguments: OrderTrackingArgs(
                initialQuery: order.orderLabel,
                showDeliveredOnly:
                    order.status == MerchantOrderStatus.completed,
              ),
            );
          },
          primaryLabel: order.hasCustomerProfile
              ? 'محادثة العميل'
              : 'محادثة الطلب',
          secondaryLabel: 'تتبع التفاصيل',
        );
      },
    );
  }

  Future<void> _openServiceSheet(MerchantServiceRecord service) async {
    final provider = bookingProviders.firstWhere(
      (item) => item.title == service.title,
      orElse: () => bookingProviders.first,
    );
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x660D0C0C),
      builder: (sheetContext) {
        return _MerchantActionSheet(
          title: service.title,
          subtitle: service.category,
          status: service.statusLabel,
          onPrimaryTap: () {
            Navigator.of(sheetContext).pop();
            Navigator.of(context).pushNamed(
              AppRoutes.bookService,
              arguments: BookServiceArgs(provider: provider),
            );
          },
          onSecondaryTap: () {
            Navigator.of(sheetContext).pop();
            Navigator.of(context).pushNamed(
              AppRoutes.storeMessage,
              arguments: StoreMessageArgs(
                initialMessage:
                    'مرحبًا، أحتاج دعمًا بخصوص خدمة ${service.title}.',
              ),
            );
          },
          primaryLabel: 'عرض الخدمة',
          secondaryLabel: 'راسل الدعم',
        );
      },
    );
  }

  void _submitSearch(String value) {
    if (value.trim().isEmpty) {
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.search, arguments: value.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              child: Row(
                children: [
                  _CircleActionButton(
                    icon: Icons.arrow_forward_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MerchantSearchField(
                      controller: _searchController,
                      onSubmitted: _submitSearch,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _MerchantTabButton(
                      label: 'خدمات التاجر',
                      icon: Icons.work_outline_rounded,
                      isSelected: _currentTab == MerchantCenterTab.services,
                      onTap: () => setState(
                        () => _currentTab = MerchantCenterTab.services,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MerchantTabButton(
                      label: 'مركز الطلبات',
                      icon: Icons.edit_note_rounded,
                      isSelected: _currentTab == MerchantCenterTab.orders,
                      onTap: () => setState(
                        () => _currentTab = MerchantCenterTab.orders,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      (_currentTab == MerchantCenterTab.orders
                              ? const [
                                  'الكل',
                                  'تم تنفيذ الطلب',
                                  'جاري المراجعة',
                                  'تم رفض الطلب',
                                  'عميل جديد',
                                  'الرياض',
                                ]
                              : const ['الكل', 'المنشورة', 'بحاجة مراجعة'])
                          .map(
                            (filter) => ChoiceChip(
                              label: Text(filter),
                              selected: _currentTab == MerchantCenterTab.orders
                                  ? _selectedOrderFilter == filter
                                  : _selectedServiceFilter == filter,
                              selectedColor: AppColors.primarySurface,
                              labelStyle: TextStyle(
                                color:
                                    ((_currentTab == MerchantCenterTab.orders
                                            ? _selectedOrderFilter
                                            : _selectedServiceFilter) ==
                                        filter)
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                                fontWeight: FontWeight.w700,
                              ),
                              onSelected: (_) => setState(() {
                                if (_currentTab == MerchantCenterTab.orders) {
                                  _selectedOrderFilter = filter;
                                } else {
                                  _selectedServiceFilter = filter;
                                }
                              }),
                            ),
                          )
                          .toList(growable: false),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _currentTab == MerchantCenterTab.orders
                    ? _MerchantOrdersView(
                        key: const ValueKey('orders'),
                        records: _filteredOrders,
                        onTap: _openOrderSheet,
                      )
                    : _MerchantServicesView(
                        key: const ValueKey('services'),
                        services: _filteredServices,
                        onTap: _openServiceSheet,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MerchantSearchField extends StatelessWidget {
  const _MerchantSearchField({
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: controller,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.title,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          hintText: 'بحث عن خدمة',
          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.placeholder,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          suffixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF637D92),
            size: 24,
          ),
        ),
        onSubmitted: onSubmitted,
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: AppColors.body, size: 24),
      ),
    );
  }
}

class _MerchantTabButton extends StatelessWidget {
  const _MerchantTabButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected
        ? AppColors.primary
        : const Color(0xFFE7EBEF);
    final textColor = isSelected ? AppColors.primary : const Color(0xFFC2CDD6);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 5),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: textColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MerchantOrdersView extends StatelessWidget {
  const _MerchantOrdersView({
    super.key,
    required this.records,
    required this.onTap,
  });

  final List<MerchantOrderRecord> records;
  final ValueChanged<MerchantOrderRecord> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _MerchantHeaderRow(),
        Expanded(
          child: records.isEmpty
              ? const _MerchantEmptyState(
                  message: 'لا توجد طلبات مطابقة لهذه الفلاتر الآن.',
                )
              : ListView.builder(
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final item = records[index];
                    return InkWell(
                      onTap: () => onTap(item),
                      child: _MerchantOrderRow(item: item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _MerchantHeaderRow extends StatelessWidget {
  const _MerchantHeaderRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        children: const [
          _MerchantHeaderCell(width: 115, text: 'الطلبات'),
          _MerchantHeaderCell(width: 87, text: 'النوع'),
          _MerchantHeaderCell(width: 122, text: 'التاريخ'),
          _MerchantHeaderCell(width: 98, text: 'حالة الطلب'),
        ],
      ),
    );
  }
}

class _MerchantHeaderCell extends StatelessWidget {
  const _MerchantHeaderCell({required this.width, required this.text});

  final double width;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 47,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFF3F4F6)),
          bottom: BorderSide(color: Color(0xFFF3F4F6)),
        ),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.title,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MerchantOrderRow extends StatelessWidget {
  const _MerchantOrderRow({required this.item});

  final MerchantOrderRecord item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        children: [
          SizedBox(width: 115, child: _OrdersCell(item: item)),
          SizedBox(
            width: 87,
            child: _CenteredChip(
              label: item.category,
              backgroundColor: Colors.white,
              textColor: const Color(0xFF7991A4),
              borderColor: const Color(0xFFF3F4F6),
            ),
          ),
          SizedBox(
            width: 122,
            child: _CenteredText(
              text: item.date,
              color: const Color(0xFF7991A4),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(
            width: 98,
            child: _CenteredChip(
              label: item.status.label,
              backgroundColor: _statusBackground(item.status),
              textColor: _statusText(item.status),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusBackground(MerchantOrderStatus status) {
    switch (status) {
      case MerchantOrderStatus.completed:
      case MerchantOrderStatus.newClient:
        return const Color(0xFFDDFaf2);
      case MerchantOrderStatus.reviewing:
        return const Color(0xFFFFEED9);
      case MerchantOrderStatus.rejected:
        return const Color(0xFFFADCDF);
      case MerchantOrderStatus.city:
        return Colors.white;
    }
  }

  Color _statusText(MerchantOrderStatus status) {
    switch (status) {
      case MerchantOrderStatus.completed:
      case MerchantOrderStatus.newClient:
        return const Color(0xFF1ED29C);
      case MerchantOrderStatus.reviewing:
        return const Color(0xFFFE991E);
      case MerchantOrderStatus.rejected:
        return const Color(0xFFE84E5D);
      case MerchantOrderStatus.city:
        return const Color(0xFF7991A4);
    }
  }
}

class _OrdersCell extends StatelessWidget {
  const _OrdersCell({required this.item});

  final MerchantOrderRecord item;

  @override
  Widget build(BuildContext context) {
    if (!item.hasCustomerProfile) {
      return _OrderIdCell(orderLabel: item.orderLabel);
    }

    return Container(
      height: 57.8,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              item.avatarPath!,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.customerName!,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.title,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.customerPhone!,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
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

class _OrderIdCell extends StatelessWidget {
  const _OrderIdCell({required this.orderLabel});

  final String orderLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 57.8,
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        orderLabel,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.title,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

class _CenteredText extends StatelessWidget {
  const _CenteredText({
    required this.text,
    required this.color,
    this.fontSize = 12,
    this.fontWeight = FontWeight.w500,
  });

  final String text;
  final Color color;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 57.8,
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color,
            fontSize: fontSize,
            fontWeight: fontWeight,
          ),
        ),
      ),
    );
  }
}

class _CenteredChip extends StatelessWidget {
  const _CenteredChip({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 57.8,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _MerchantServicesView extends StatelessWidget {
  const _MerchantServicesView({
    super.key,
    required this.services,
    required this.onTap,
  });

  final List<MerchantServiceRecord> services;
  final ValueChanged<MerchantServiceRecord> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: _MerchantMetricCard(
                title: '${services.where((item) => item.isPublished).length}',
                subtitle: 'الخدمات المنشورة',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MerchantMetricCard(
                title: '${services.length}',
                subtitle: 'إجمالي الخدمات',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (services.isEmpty)
          const _MerchantEmptyState(
            message: 'لا توجد خدمات مطابقة لهذه الفلاتر الآن.',
          )
        else
          ...services.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MerchantServiceCard(
                service: service,
                onTap: () => onTap(service),
              ),
            ),
          ),
      ],
    );
  }
}

class _MerchantEmptyState extends StatelessWidget {
  const _MerchantEmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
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

class _MerchantMetricCard extends StatelessWidget {
  const _MerchantMetricCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.primary,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MerchantServiceCard extends StatelessWidget {
  const _MerchantServiceCard({required this.service, required this.onTap});

  final MerchantServiceRecord service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                service.imagePath,
                width: 76,
                height: 76,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: service.isPublished
                              ? const Color(0xFFDDFaf2)
                              : const Color(0xFFFFEED9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          service.statusLabel,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: service.isPublished
                                    ? const Color(0xFF1ED29C)
                                    : const Color(0xFFFE991E),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          service.title,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    service.subtitle,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB84D),
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        service.rating,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.title,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      _MerchantInfoChip(label: service.location),
                      const SizedBox(width: 8),
                      _MerchantInfoChip(label: service.category),
                    ],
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

class _MerchantInfoChip extends StatelessWidget {
  const _MerchantInfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: const Color(0xFF7991A4),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MerchantActionSheet extends StatelessWidget {
  const _MerchantActionSheet({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onPrimaryTap,
    required this.onSecondaryTap,
    required this.primaryLabel,
    required this.secondaryLabel,
  });

  final String title;
  final String subtitle;
  final String status;
  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;
  final String primaryLabel;
  final String secondaryLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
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
            title,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              status,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onPrimaryTap,
              child: Text(primaryLabel),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onSecondaryTap,
              child: Text(secondaryLabel),
            ),
          ),
        ],
      ),
    );
  }
}
