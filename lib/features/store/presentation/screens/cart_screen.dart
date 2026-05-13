import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../profile/presentation/data/profile_data.dart';
import '../data/store_data.dart';
import '../widgets/store_overlays.dart';
import 'store_message_screen.dart';

class CartScreenArgs {
  const CartScreenArgs({
    this.initialProduct,
    this.initialCoupon,
    this.startAtPaymentMethods = false,
  });

  final StoreProduct? initialProduct;
  final String? initialCoupon;
  final bool startAtPaymentMethods;
}

class CartScreen extends StatefulWidget {
  const CartScreen({
    super.key,
    this.initialProduct,
    this.initialCoupon,
    this.startAtPaymentMethods = false,
  });

  final StoreProduct? initialProduct;
  final String? initialCoupon;
  final bool startAtPaymentMethods;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

enum _CartStage { items, paymentMethods, review }

enum _PaymentKind { card, applePay, cashOnDelivery, mada, stcPay }

class _CartScreenState extends State<CartScreen> {
  late final List<_CartEntry> _items;
  late final List<StoredPaymentCard> _savedCards;
  _CartStage _stage = _CartStage.items;
  _PaymentKind _selectedPaymentKind = _PaymentKind.card;
  late StoredPaymentCard _selectedCard;
  StoreAddress _address = const StoreAddress(
    country: 'المملكة العربية السعودية',
    city: 'الرياض',
    street: 'عنواني الاساسي حاليا المضاف مسبقا..',
    district: 'الياسمين',
    houseNumber: '22',
  );
  late final TextEditingController _couponController;
  late bool _couponApplied;

  @override
  void initState() {
    super.initState();
    final seed = widget.initialProduct ?? defaultStoreProduct;
    _couponController = TextEditingController(
      text: widget.initialCoupon ?? 'A4C0',
    );
    _couponApplied = _couponController.text.trim().isNotEmpty;
    if (widget.startAtPaymentMethods) {
      _stage = _CartStage.paymentMethods;
    }
    _savedCards = const [
      StoredPaymentCard(
        holderName: 'سومي',
        cardNumber: '1234 5678 9012 6568',
        expiry: '12/2024',
        cvc: '123',
      ),
      StoredPaymentCard(
        holderName: 'سومي',
        cardNumber: '1234 5678 9012 4321',
        expiry: '11/2026',
        cvc: '321',
      ),
    ];
    _selectedCard = _savedCards.first;
    _items = [
      _CartEntry(
        product: seed,
        quantity: 1,
        size: seed.sizes.last,
        color: seed.colors.first,
      ),
      _CartEntry(
        product: storeProducts[1],
        quantity: 1,
        size: storeProducts[1].sizes.last,
        color: storeProducts[1].colors.first,
      ),
      _CartEntry(
        product: storeProducts[2],
        quantity: 1,
        size: storeProducts[2].sizes.first,
        color: storeProducts[2].colors.first,
      ),
    ];
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  double get _subtotal {
    return _items.fold<double>(
      0,
      (sum, item) => sum + (_priceValue(item.product.price) * item.quantity),
    );
  }

  double get _discount {
    if (!_couponApplied) {
      return 0;
    }
    final coupon = _couponController.text.trim().toUpperCase();
    if (coupon == 'SUMI25') {
      return _subtotal * 0.25;
    }
    if (coupon == 'BRIDE15') {
      return _subtotal * 0.15;
    }
    if (coupon == 'STORE20') {
      return _subtotal * 0.20;
    }
    return 8;
  }

  double get _total {
    final result = _subtotal - _discount;
    return result < 0 ? 0 : result;
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (_stage) {
      _CartStage.items => 'عربتي',
      _CartStage.paymentMethods => 'اختر طريقة الدفع',
      _CartStage.review => 'مراجعة الطلب',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            _CartAppBar(
              title: title,
              onBack: () {
                if (_stage == _CartStage.items) {
                  Navigator.of(context).maybePop();
                } else if (_stage == _CartStage.paymentMethods) {
                  setState(() {
                    _stage = _CartStage.items;
                  });
                } else {
                  setState(() {
                    _stage = _CartStage.paymentMethods;
                  });
                }
              },
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  _CheckoutInfoCard(
                    title: 'تعديل العنوان',
                    subtitle: 'العنوان : ${_address.summary}',
                    icon: Icons.location_on_outlined,
                    onTap: _editAddress,
                  ),
                  const SizedBox(height: 16),
                  if (_stage == _CartStage.review)
                    _CheckoutInfoCard(
                      title: 'تغيير',
                      subtitle: _paymentSummary,
                      icon: Icons.credit_card_rounded,
                      onTap: () {
                        setState(() {
                          _stage = _CartStage.paymentMethods;
                        });
                      },
                    ),
                  if (_stage == _CartStage.review) const SizedBox(height: 16),
                  ...List.generate(
                    _items.length,
                    (index) => Padding(
                      padding: EdgeInsets.only(
                        bottom: index == _items.length - 1 ? 0 : 12,
                      ),
                      child: _CartItemTile(
                        entry: _items[index],
                        onIncrease: () =>
                            _updateQuantity(index, _items[index].quantity + 1),
                        onDecrease: () =>
                            _updateQuantity(index, _items[index].quantity - 1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _CouponCard(
                    controller: _couponController,
                    isApplied: _couponApplied,
                    onOpenDiscountCard: () => Navigator.of(context).pushNamed(
                      AppRoutes.discountCard,
                      arguments: DiscountCardScreenArgs(
                        initialCode: _couponController.text.trim().isEmpty
                            ? null
                            : _couponController.text.trim(),
                      ),
                    ),
                    onApply: () {
                      setState(() {
                        _couponApplied = _couponController.text
                            .trim()
                            .isNotEmpty;
                      });
                    },
                    onRemove: () {
                      setState(() {
                        _couponApplied = false;
                      });
                    },
                  ),
                  if (_stage == _CartStage.paymentMethods) ...[
                    const SizedBox(height: 18),
                    _PaymentOptionsSection(
                      selectedKind: _selectedPaymentKind,
                      selectedCard: _selectedCard,
                      onSelect: (kind) {
                        setState(() {
                          _selectedPaymentKind = kind;
                        });
                      },
                      onAddCard: _addNewCard,
                      onShowCards: _showSavedCards,
                    ),
                  ],
                  const SizedBox(height: 18),
                  _TotalsCard(
                    subtotal: _subtotal,
                    discount: _discount,
                    total: _total,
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
                  onPressed: _advance,
                  child: Text(switch (_stage) {
                    _CartStage.items => 'الدفع',
                    _CartStage.paymentMethods => 'تاكيد',
                    _CartStage.review => 'تأكيد الطلب',
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _paymentSummary {
    return switch (_selectedPaymentKind) {
      _PaymentKind.card =>
        '${_selectedCard.title}\nExp ${_selectedCard.expiry}',
      _PaymentKind.applePay => 'apple Pay',
      _PaymentKind.cashOnDelivery => 'الدفع عند استلام',
      _PaymentKind.mada => 'مدى',
      _PaymentKind.stcPay => 'stc pay',
    };
  }

  void _advance() {
    if (_stage == _CartStage.items) {
      setState(() {
        _stage = _CartStage.paymentMethods;
      });
      return;
    }

    if (_stage == _CartStage.paymentMethods) {
      setState(() {
        _stage = _CartStage.review;
      });
      return;
    }

    _confirmOrder();
  }

  Future<void> _editAddress() async {
    final updated = await showStoreAddressSheet(
      context,
      initialAddress: _address,
    );
    if (updated != null && mounted) {
      setState(() {
        _address = updated;
      });
    }
  }

  Future<void> _addNewCard() async {
    final card = await showPaymentCardSheet(context);
    if (card != null && mounted) {
      setState(() {
        _savedCards.insert(0, card);
        _selectedCard = card;
        _selectedPaymentKind = _PaymentKind.card;
      });
    }
  }

  Future<void> _showSavedCards() async {
    final outerContext = context;
    final navigator = Navigator.of(outerContext);
    final selected = await showModalBottomSheet<StoredPaymentCard>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('إغلاق'),
                  ),
                  const Spacer(),
                  Text(
                    'بطاقات الدفع',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  FilledButton.tonal(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await _addNewCard();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primarySurface,
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(130, 42),
                    ),
                    child: const Text('أضافة بطاقة دفع'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ..._savedCards.map(
                (card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SavedCardTile(
                    card: card,
                    isSelected: card == _selectedCard,
                    onTap: () => Navigator.of(context).pop(card),
                  ),
                ),
              ),
              _StaticWalletTile(
                title: 'Paypal',
                subtitle: 'Exp 12/2024',
                onTap: () {
                  Navigator.of(context).pop();
                  Future<void>.delayed(const Duration(milliseconds: 120), () {
                    if (!mounted) {
                      return;
                    }
                    navigator.pushNamed(AppRoutes.wallet);
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedCard = selected;
        _selectedPaymentKind = _PaymentKind.card;
      });
    }
  }

  Future<void> _confirmOrder() async {
    if (_selectedPaymentKind == _PaymentKind.stcPay) {
      await _showFailureDialog();
      return;
    }

    await _showSuccessDialog();
  }

  Future<void> _showSuccessDialog() async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => _StatusDialog(
        title: 'تم الدفع بنجاح',
        message: 'يمكنك مراجعة حالة الطلب فى طلباتك.',
        primaryLabel: 'تتبع طلبك الان',
        secondaryLabel: 'موافق',
        onPrimary: () => Navigator.of(context).pop('track'),
        onSecondary: () => Navigator.of(context).pop('ok'),
      ),
    );

    if (action == 'track' && mounted) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.orderTracking);
    }
  }

  Future<void> _showFailureDialog() async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => _StatusDialog(
        title: 'فشل عملية الدفع',
        message: 'حاول مرة أخرى أو استخدم طريقة دفع مختلفة',
        primaryLabel: 'اعادة المحاولة',
        secondaryLabel: 'الاتصال بالدعم',
        onPrimary: () => Navigator.of(context).pop('retry'),
        onSecondary: () => Navigator.of(context).pop('support'),
      ),
    );

    if (action == 'retry' && mounted) {
      setState(() {
        _stage = _CartStage.paymentMethods;
      });
      return;
    }

    if (action == 'support' && mounted) {
      Navigator.of(context).pushNamed(
        AppRoutes.storeMessage,
        arguments: const StoreMessageArgs(
          initialMessage: 'مرحبًا، واجهت مشكلة أثناء إتمام عملية الدفع.',
        ),
      );
    }
  }

  void _updateQuantity(int index, int nextValue) {
    if (nextValue < 1) {
      return;
    }
    setState(() {
      _items[index] = _items[index].copyWith(quantity: nextValue);
    });
  }

  double _priceValue(String label) {
    final digits = label.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(digits) ?? 0;
  }
}

class _CartEntry {
  const _CartEntry({
    required this.product,
    required this.quantity,
    required this.size,
    required this.color,
  });

  final StoreProduct product;
  final int quantity;
  final String size;
  final StoreColorChoice color;

  _CartEntry copyWith({int? quantity}) {
    return _CartEntry(
      product: product,
      quantity: quantity ?? this.quantity,
      size: size,
      color: color,
    );
  }
}

class _CartAppBar extends StatelessWidget {
  const _CartAppBar({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),
          const Spacer(),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _CheckoutInfoCard extends StatelessWidget {
  const _CheckoutInfoCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Spacer(),
          Expanded(
            child: Text(
              subtitle,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(icon, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.entry,
    required this.onIncrease,
    required this.onDecrease,
  });

  final _CartEntry entry;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              image: DecorationImage(
                image: AssetImage(entry.product.imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.product.title,
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'المقاس: ${entry.size}، اللون: ${entry.color.label}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 88,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: onDecrease,
                              icon: const Icon(Icons.remove_rounded, size: 18),
                            ),
                          ),
                          Text('${entry.quantity}'),
                          Expanded(
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: onIncrease,
                              icon: const Icon(Icons.add_rounded, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      entry.product.price,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({
    required this.controller,
    required this.isApplied,
    required this.onOpenDiscountCard,
    required this.onApply,
    required this.onRemove,
  });

  final TextEditingController controller;
  final bool isApplied;
  final VoidCallback onOpenDiscountCard;
  final VoidCallback onApply;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: <Widget>[
              TextButton(
                onPressed: onOpenDiscountCard,
                child: const Text('بطاقات الخصم'),
              ),
              const Spacer(),
              Text(
                'كوبون الخصم',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              FilledButton.tonal(
                onPressed: isApplied ? onRemove : onApply,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarySurface,
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(88, 52),
                ),
                child: Text(isApplied ? 'إزالة' : 'تطبيق'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: 'A4C0',
                    filled: true,
                    fillColor: const Color(0xFFF8F9FB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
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

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.subtotal,
    required this.discount,
    required this.total,
  });

  final double subtotal;
  final double discount;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          _SummaryRow(label: 'الشحن', value: 'مجاني'),
          const SizedBox(height: 10),
          if (discount > 0) ...[
            _SummaryRow(
              label: 'الخصم',
              value: '-${discount.toStringAsFixed(2)} ريال',
              valueColor: AppColors.accentRed,
            ),
            const SizedBox(height: 10),
          ],
          _SummaryRow(
            label: 'المجموع الفرعي',
            value: '${subtotal.toStringAsFixed(2)} ريال',
          ),
          const Divider(height: 28),
          _SummaryRow(
            label: 'الإجمالي',
            value: '${total.toStringAsFixed(2)} ريال',
            valueColor: AppColors.primary,
            emphasize: true,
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
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: valueColor,
      fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
      fontSize: emphasize ? 18 : 14,
    );

    return Row(
      children: [
        Text(value, style: style),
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

class _PaymentOptionsSection extends StatelessWidget {
  const _PaymentOptionsSection({
    required this.selectedKind,
    required this.selectedCard,
    required this.onSelect,
    required this.onAddCard,
    required this.onShowCards,
  });

  final _PaymentKind selectedKind;
  final StoredPaymentCard selectedCard;
  final ValueChanged<_PaymentKind> onSelect;
  final VoidCallback onAddCard;
  final VoidCallback onShowCards;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر طريقة الدفع',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          _PaymentOptionTile(
            title: selectedCard.maskedNumber,
            subtitle: selectedCard.title,
            isSelected: selectedKind == _PaymentKind.card,
            onTap: () => onSelect(_PaymentKind.card),
          ),
          _PaymentOptionTile(
            title: 'apple Pay',
            isSelected: selectedKind == _PaymentKind.applePay,
            onTap: () => onSelect(_PaymentKind.applePay),
          ),
          _PaymentOptionTile(
            title: 'الدفع عند استلام',
            isSelected: selectedKind == _PaymentKind.cashOnDelivery,
            onTap: () => onSelect(_PaymentKind.cashOnDelivery),
          ),
          _PaymentOptionTile(
            title: 'مدى',
            isSelected: selectedKind == _PaymentKind.mada,
            onTap: () => onSelect(_PaymentKind.mada),
          ),
          _PaymentOptionTile(
            title: 'stc pay',
            isSelected: selectedKind == _PaymentKind.stcPay,
            onTap: () => onSelect(_PaymentKind.stcPay),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton(
                onPressed: onShowCards,
                child: const Text('بطاقات الدفع'),
              ),
              const Spacer(),
              FilledButton.tonal(
                onPressed: onAddCard,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarySurface,
                  foregroundColor: AppColors.primary,
                  minimumSize: const Size(0, 40),
                ),
                child: const Text('اضافة بطاقة جديدة'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.title,
    this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          color: isSelected ? AppColors.primarySurface : Colors.white,
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.primary : AppColors.textSoft,
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedCardTile extends StatelessWidget {
  const _SavedCardTile({
    required this.card,
    required this.isSelected,
    required this.onTap,
  });

  final StoredPaymentCard card;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.credit_card_outlined,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Exp ${card.expiry}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StaticWalletTile extends StatelessWidget {
  const _StaticWalletTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.account_balance_wallet_outlined),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusDialog extends StatelessWidget {
  const _StatusDialog({
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
  });

  final String title;
  final String message;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                color: AppColors.primary,
                size: 36,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
            const SizedBox(height: 10),
            TextButton(onPressed: onSecondary, child: Text(secondaryLabel)),
          ],
        ),
      ),
    );
  }
}
