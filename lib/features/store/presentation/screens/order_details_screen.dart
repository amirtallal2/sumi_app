import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/app_routes.dart';
import '../data/store_data.dart';
import 'cart_screen.dart';
import 'store_message_screen.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, this.order});

  final StoreOrder? order;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late bool _isDelivered;

  StoreOrder get _order => widget.order ?? defaultStoreOrder;

  bool get _showDeliveredState => _isDelivered || _order.isDelivered;

  @override
  void initState() {
    super.initState();
    _isDelivered = _order.isDelivered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  const Spacer(),
                  Text(
                    'تفاصيل الطلب',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                children: [
                  _DetailsCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: _order.id),
                                );
                                if (!mounted) {
                                  return;
                                }
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ رقم الطلب'),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              _showDeliveredState
                                  ? 'فى 20 ديسمبر 2023'
                                  : _order.createdAtLabel,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                            const Spacer(),
                            Text(
                              '#${_order.id}',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: AppColors.title,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'رقم الطلب :',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ...List.generate(_order.timeline.length, (index) {
                          final step = _order.timeline[index];
                          final isLast = index == _order.timeline.length - 1;
                          final isActive = isLast
                              ? (_showDeliveredState || step.isActive)
                              : step.isActive;
                          return _TimelineRow(
                            title: step.title,
                            subtitle: isLast && _showDeliveredState
                                ? 'يمكنك الآن تقييم المنتجات'
                                : step.subtitle,
                            isActive: isActive,
                            onTap: isLast && !_showDeliveredState
                                ? () {
                                    setState(() {
                                      _isDelivered = true;
                                    });
                                  }
                                : null,
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _DetailsCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'العنوان : ${_order.addressSummary}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.title),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'منتجات الطلب',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 14),
                        ...List.generate(_order.items.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == _order.items.length - 1 ? 0 : 12,
                            ),
                            child: _OrderProductTile(
                              item: _order.items[index],
                              onTap: () => Navigator.of(context).pushNamed(
                                AppRoutes.storeProduct,
                                arguments: _order.items[index].product,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _DetailsCard(
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: 'طريقة الدفع',
                          value: _order.paymentMethod,
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
                          label: 'الشحن',
                          value: _order.shippingLabel,
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
                          label: 'الخصم',
                          value: _order.discountLabel,
                          valueColor: AppColors.accentRed,
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
                          label: 'المجموع الفرعي',
                          value: _order.subtotalLabel,
                        ),
                        const Divider(height: 28),
                        _SummaryRow(
                          label: 'الإجمالي',
                          value: _order.totalLabel,
                          emphasize: true,
                          valueColor: AppColors.primary,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.tonal(
                                onPressed: () => Navigator.of(context).pushNamed(
                                  AppRoutes.storeMessage,
                                  arguments: StoreMessageArgs(
                                    initialMessage:
                                        'مرحبًا، أحتاج دعمًا بخصوص الطلب #${_order.id}.',
                                    trackedOrderQuery: _order.id,
                                  ),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primarySurface,
                                  foregroundColor: AppColors.primary,
                                ),
                                child: const Text('الدعم'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                onPressed: () =>
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.cart,
                                      arguments: CartScreenArgs(
                                        initialProduct:
                                            _order.items.first.product,
                                        startAtPaymentMethods: true,
                                      ),
                                    ),
                                child: const Text('إعادة الطلب'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 20,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: FilledButton(
                  onPressed: _showDeliveredState
                      ? _openRatingSheet
                      : _confirmCancellation,
                  child: Text(
                    _showDeliveredState ? 'تقييم المنتجات!' : 'الغاء الطلب',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancellation() async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('تأكيد إلغاء طلبك!', textAlign: TextAlign.center),
        content: const Text(
          'قد يتم خصم رسوم الشحن في حال الغاء الطلب.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('لا . البقاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('نعم الغاء الطلب'),
          ),
        ],
      ),
    );

    if (shouldCancel == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم استلام طلب الإلغاء بنجاح')),
      );
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _openRatingSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _RatingSheet(product: _order.items.first.product),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.isActive,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dotColor = isActive ? AppColors.primary : AppColors.placeholder;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 14,
              height: 14,
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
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

class _OrderProductTile extends StatelessWidget {
  const _OrderProductTile({required this.item, this.onTap});

  final StoreOrderItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              item.product.imagePath,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.title,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'المقاس: ${item.size}، اللون: ${item.colorLabel}، الكمية: ${item.quantity}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.product.price,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.title,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: valueColor,
            fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
            fontSize: emphasize ? 18 : 14,
          ),
        ),
        const Spacer(),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _RatingSheet extends StatefulWidget {
  const _RatingSheet({required this.product});

  final StoreProduct product;

  @override
  State<_RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<_RatingSheet> {
  int _rating = 5;
  final TextEditingController _commentController = TextEditingController();
  final List<String> _attachments = <String>[];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تقييم المنتجات',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              _OrderProductTile(
                item: StoreOrderItem(
                  product: widget.product,
                  quantity: 1,
                  size: widget.product.sizes.first,
                  colorLabel: widget.product.colors.first.label,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'تقييمك *',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(
                  5,
                  (index) => IconButton(
                    onPressed: () {
                      setState(() {
                        _rating = 5 - index;
                      });
                    },
                    icon: Icon(
                      _rating >= (5 - index)
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppColors.accentOrange,
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'رأيك في المنتج *',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _commentController,
                minLines: 4,
                maxLines: 5,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: 'اكتب تعليقك هنا',
                  filled: true,
                  fillColor: const Color(0xFFF8F9FB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _attachImage,
                icon: const Icon(Icons.image_outlined),
                label: const Text('إضافة الصور'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  side: const BorderSide(color: AppColors.border),
                ),
              ),
              if (_attachments.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    reverse: false,
                    scrollDirection: Axis.horizontal,
                    itemCount: _attachments.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) => ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        _attachments[index],
                        width: 76,
                        height: 76,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _submit,
                child: const Text('ارسال التقييم'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    Navigator.of(context).pop();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('تم اضافة التقييم', textAlign: TextAlign.center),
        content: const Text(
          'شكرأ لك على تقييم المنتج والمساهمة في تحسين تقديم أفضل الخدمات لرضاء العملاء',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _attachImage() {
    final candidates = <String>[
      widget.product.imagePath,
      ...widget.product.galleryImages.take(2),
    ];
    for (final image in candidates) {
      if (_attachments.contains(image)) {
        continue;
      }
      setState(() {
        _attachments.add(image);
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إضافة كل الصور المتاحة لهذا المنتج')),
    );
  }
}
