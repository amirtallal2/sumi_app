import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/store_data.dart';

class OrderTrackingArgs {
  const OrderTrackingArgs({
    this.initialQuery = '',
    this.showDeliveredOnly = false,
  });

  final String initialQuery;
  final bool showDeliveredOnly;
}

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({
    super.key,
    this.initialQuery = '',
    this.showDeliveredOnly = false,
  });

  final String initialQuery;
  final bool showDeliveredOnly;

  @override
  Widget build(BuildContext context) {
    final orders = _filteredOrders;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 34),
          children: [
            const _OrdersHeader(),
            const SizedBox(height: 40),
            if (orders.isEmpty)
              const _OrdersEmptyState()
            else
              ...orders.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FigmaOrderCard(
                    order: order,
                    onTap: () => _openOrder(context, order.linkedOrder),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<_FigmaOrderData> get _filteredOrders {
    Iterable<_FigmaOrderData> orders = _figmaOrders;
    if (showDeliveredOnly) {
      orders = orders.where((order) => order.isDelivered);
    }
    final query = initialQuery.trim();
    if (query.isNotEmpty) {
      final filtered = orders.where(
        (order) =>
            order.number.contains(query) ||
            order.status.contains(query) ||
            order.date.contains(query),
      );
      orders = filtered.isEmpty ? orders : filtered;
    }
    return orders.toList(growable: false);
  }

  void _openOrder(BuildContext context, StoreOrder? order) {
    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تفاصيل الطلب الملغي غير متاحة حالياً')),
      );
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.orderDetails, arguments: order);
  }
}

abstract final class _OrderFigmaAssets {
  static const back = 'assets/svg/profile/orders_arrow_sm_right.svg';
  static const car = 'assets/svg/profile/orders_car_side.svg';
  static const arrow =
      'assets/svg/profile/orders_huge_icon_arrows_bulk_arrow_left_rectangle.svg';
}

List<_FigmaOrderData> get _figmaOrders {
  return [
    _FigmaOrderData(
      number: '165650606',
      date: '20 أكتوبر 2024 - 08:00 صباحاً',
      status: 'جارى تجهيز الطلب',
      statusColor: AppColors.primary,
      iconBackground: AppColors.primarySurface,
      linkedOrder: storeOrders[2],
    ),
    _FigmaOrderData(
      number: '21547274',
      date: '20 أكتوبر 2024 - 08:00 صباحاً',
      status: 'تم توصيل الطلب بنجاح',
      statusColor: const Color(0xFF1AB385),
      iconBackground: AppColors.primarySurface,
      linkedOrder: storeOrders[1],
      isDelivered: true,
    ),
    _FigmaOrderData(
      number: '2404582',
      date: '20 أكتوبر 2024 - 08:00 صباحاً',
      status: 'طلبك فى الطريق!',
      statusColor: const Color(0xFFF68801),
      iconBackground: AppColors.primarySurface,
      linkedOrder: storeOrders[0],
    ),
    const _FigmaOrderData(
      number: '389720',
      date: '20 أكتوبر 2024 - 08:00 صباحاً',
      status: 'تم الغاء طلبك',
      statusColor: Color(0xFFD01B2D),
      iconBackground: AppColors.border,
    ),
  ];
}

class _OrdersHeader extends StatelessWidget {
  const _OrdersHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _OrdersCircleButton(
          onTap: () => Navigator.of(context).maybePop(),
          child: SvgPicture.asset(
            _OrderFigmaAssets.back,
            width: 24,
            height: 24,
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Text(
            'طلبات الشراء',
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _OrdersCircleButton extends StatelessWidget {
  const _OrdersCircleButton({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(60),
      child: Container(
        width: 55,
        height: 55,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    );
  }
}

class _FigmaOrderCard extends StatelessWidget {
  const _FigmaOrderCard({required this.order, required this.onTap});

  final _FigmaOrderData order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 150,
        padding: const EdgeInsets.fromLTRB(20, 19, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFEAEAEA)),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: order.iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    _OrderFigmaAssets.car,
                    width: 24,
                    height: 24,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'طلب رقم #${order.number}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.title,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.39,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        order.date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF4A5E6D),
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                SvgPicture.asset(
                  _OrderFigmaAssets.arrow,
                  width: 28,
                  height: 28,
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(height: 1, thickness: 1, color: Color(0xFFEAEAEA)),
            const SizedBox(height: 17),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RichText(
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF4A5E6D),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.39,
                  ),
                  children: [
                    const TextSpan(text: 'حالة الطلب : '),
                    TextSpan(
                      text: order.status,
                      style: TextStyle(color: order.statusColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersEmptyState extends StatelessWidget {
  const _OrdersEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEAEAEA)),
      ),
      child: Text(
        'لا توجد طلبات شراء مطابقة الآن.',
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textMuted,
          height: 1.5,
        ),
      ),
    );
  }
}

class _FigmaOrderData {
  const _FigmaOrderData({
    required this.number,
    required this.date,
    required this.status,
    required this.statusColor,
    required this.iconBackground,
    this.linkedOrder,
    this.isDelivered = false,
  });

  final String number;
  final String date;
  final String status;
  final Color statusColor;
  final Color iconBackground;
  final StoreOrder? linkedOrder;
  final bool isDelivered;
}
