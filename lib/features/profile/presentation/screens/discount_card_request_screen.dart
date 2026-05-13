import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/profile_data.dart';

abstract final class _DiscountRequestAssets {
  static const back =
      'assets/svg/profile/discount_request_address_arrow_sm_right.svg';
  static const checkBg = 'assets/svg/profile/discount_request_address_bg.svg';
  static const check = 'assets/svg/profile/discount_request_address_check.svg';
  static const chevron =
      'assets/svg/profile/discount_request_address_icon_chevron_down.svg';
  static const coupon =
      'assets/svg/profile/discount_request_payment_icon_coupon.svg';
  static const close = 'assets/svg/profile/discount_request_success_close.svg';
  static const successImage =
      'assets/images/profile/discount_request_success.png';
  static const failedImage =
      'assets/images/profile/discount_request_failed.png';
}

class DiscountCardRequestScreen extends StatefulWidget {
  const DiscountCardRequestScreen({super.key, required this.args});

  final DiscountCardRequestArgs args;

  @override
  State<DiscountCardRequestScreen> createState() =>
      _DiscountCardRequestScreenState();
}

class _DiscountCardRequestScreenState extends State<DiscountCardRequestScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _streetController;
  late final TextEditingController _neighborhoodController;
  late final TextEditingController _couponController;
  int _step = 0;
  int _paymentIndex = 0;
  String _city = 'الرياض';
  String _cardKind = 'فردي';
  bool _useSavedAddress = true;
  bool _couponApplied = true;

  double get _cardCost => widget.args.isFree ? 0 : 190.15;
  double get _discount => _couponApplied ? 8 : 0;
  double get _subtotal => (_cardCost - _discount).clamp(0, double.infinity);
  double get _total => _subtotal;

  @override
  void initState() {
    super.initState();
    final profile = profileSummaryNotifier.value;
    _nameController = TextEditingController(text: profile.name);
    _streetController = TextEditingController(
      text: 'عنواني الاساسي حاليا المضاف مسبقا..',
    );
    _neighborhoodController = TextEditingController(text: 'المنزل');
    _couponController = TextEditingController(text: 'A4C0');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _streetController.dispose();
    _neighborhoodController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: _DiscountRequestBottomBar(
          label: 'التالى',
          onPressed: _handleNext,
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              _RequestHeader(onBack: _handleBack),
              const SizedBox(height: 37),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _step == 0
                    ? _AddressStep(
                        key: const ValueKey('address'),
                        nameController: _nameController,
                        streetController: _streetController,
                        neighborhoodController: _neighborhoodController,
                        city: _city,
                        cardKind: _cardKind,
                        useSavedAddress: _useSavedAddress,
                        onUseSavedAddressChanged: (value) {
                          setState(() => _useSavedAddress = value);
                        },
                        onCityTap: () => _showPicker(
                          title: 'المدينة',
                          values: const ['الرياض', 'جدة', 'الدمام', 'القاهرة'],
                          currentValue: _city,
                          onSelected: (value) => setState(() => _city = value),
                        ),
                        onCardKindTap: () => _showPicker(
                          title: 'نوع الكارت',
                          values: const ['فردي', 'عائلي'],
                          currentValue: _cardKind,
                          onSelected: (value) =>
                              setState(() => _cardKind = value),
                        ),
                      )
                    : _PaymentStep(
                        key: const ValueKey('payment'),
                        paymentIndex: _paymentIndex,
                        couponController: _couponController,
                        couponApplied: _couponApplied,
                        cardCost: _cardCost,
                        discount: _discount,
                        subtotal: _subtotal,
                        total: _total,
                        onPaymentChanged: (index) =>
                            setState(() => _paymentIndex = index),
                        onApplyCoupon: _applyCoupon,
                        onRemoveCoupon: () =>
                            setState(() => _couponApplied = false),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBack() {
    if (_step == 1) {
      setState(() => _step = 0);
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleNext() {
    if (_step == 0) {
      if (_nameController.text.trim().isEmpty ||
          _streetController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('اكمل بيانات عنوان استلام الكارت')),
        );
        return;
      }
      setState(() => _step = 1);
      return;
    }

    if (_paymentIndex == 1) {
      _showPaymentResult(success: false);
      return;
    }
    _showPaymentResult(success: true);
  }

  void _applyCoupon() {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('اكتب كوبون الخصم أولاً')));
      return;
    }
    setState(() => _couponApplied = true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('تم تطبيق كوبون الخصم $code')));
  }

  Future<void> _showPicker({
    required String title,
    required List<String> values,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 54,
                    height: 5,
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
                const SizedBox(height: 8),
                ...values.map(
                  (value) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(value, textAlign: TextAlign.right),
                    trailing: value == currentValue
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      onSelected(value);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPaymentResult({required bool success}) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          child: _PaymentResultDialog(
            success: success,
            onClose: () {
              Navigator.of(dialogContext).pop();
              if (success) {
                Navigator.of(context).pushReplacementNamed(
                  AppRoutes.discountCardDetails,
                  arguments: DiscountCardDetailsArgs(
                    offerCode: widget.args.offerCode,
                    cardTitle: widget.args.cardTitle,
                    priceLabel: widget.args.priceLabel,
                  ),
                );
              }
            },
            onSupport: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pushNamed(AppRoutes.helpCenter);
            },
            onRetry: () {
              Navigator.of(dialogContext).pop();
              setState(() => _paymentIndex = 0);
            },
          ),
        );
      },
    );
  }
}

class _RequestHeader extends StatelessWidget {
  const _RequestHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RequestCircleButton(
          onTap: onBack,
          child: SvgPicture.asset(_DiscountRequestAssets.back, width: 24),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Text(
            'طلب كارت جديد',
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

class _AddressStep extends StatelessWidget {
  const _AddressStep({
    super.key,
    required this.nameController,
    required this.streetController,
    required this.neighborhoodController,
    required this.city,
    required this.cardKind,
    required this.useSavedAddress,
    required this.onUseSavedAddressChanged,
    required this.onCityTap,
    required this.onCardKindTap,
  });

  final TextEditingController nameController;
  final TextEditingController streetController;
  final TextEditingController neighborhoodController;
  final String city;
  final String cardKind;
  final bool useSavedAddress;
  final ValueChanged<bool> onUseSavedAddressChanged;
  final VoidCallback onCityTap;
  final VoidCallback onCardKindTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'عنوان استلام الكارت',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 24),
        _SavedAddressCard(
          isSelected: useSavedAddress,
          onTap: () => onUseSavedAddressChanged(!useSavedAddress),
        ),
        const SizedBox(height: 24),
        Text(
          'اضافة عنوان جديد',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 18),
        _RequestTextField(
          label: 'الاسم بالكامل *',
          hint: 'أسمك على الكارت',
          controller: nameController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 18),
        _RequestTextField(
          label: 'عنوان الشارع *',
          hint: 'عنوان الشارع',
          controller: streetController,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _RequestTextField(
                label: 'الحي',
                hint: 'الحي',
                controller: neighborhoodController,
                textInputAction: TextInputAction.done,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _RequestSelectField(
                label: 'المدينة',
                value: city,
                onTap: onCityTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _RequestSelectField(
          label: 'نوع الكارت *',
          value: cardKind,
          onTap: onCardKindTap,
        ),
      ],
    );
  }
}

class _SavedAddressCard extends StatelessWidget {
  const _SavedAddressCard({required this.isSelected, required this.onTap});

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SvgPicture.asset(_DiscountRequestAssets.checkBg, width: 20),
                    SvgPicture.asset(_DiscountRequestAssets.check, width: 12),
                  ],
                ),
                const SizedBox(width: 10),
                Text(
                  'استخدم عنواني الحالى',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF1BAC4B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              'المنزل',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'عنواني الاساسي حاليا المضاف مسبقا..',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF9DA2A7),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    super.key,
    required this.paymentIndex,
    required this.couponController,
    required this.couponApplied,
    required this.cardCost,
    required this.discount,
    required this.subtotal,
    required this.total,
    required this.onPaymentChanged,
    required this.onApplyCoupon,
    required this.onRemoveCoupon,
  });

  final int paymentIndex;
  final TextEditingController couponController;
  final bool couponApplied;
  final double cardCost;
  final double discount;
  final double subtotal;
  final double total;
  final ValueChanged<int> onPaymentChanged;
  final VoidCallback onApplyCoupon;
  final VoidCallback onRemoveCoupon;

  @override
  Widget build(BuildContext context) {
    const methods = [
      _PaymentMethodData('•••• •••• •••• 4679', Icons.credit_card_rounded),
      _PaymentMethodData('Google Pay', Icons.g_mobiledata_rounded),
      _PaymentMethodData('Apple Pay', Icons.apple_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تحديد طريقة الدفع *',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 20),
        ...List.generate(methods.length, (index) {
          final method = methods[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PaymentMethodTile(
              title: method.title,
              icon: method.icon,
              isSelected: paymentIndex == index,
              onTap: () => onPaymentChanged(index),
            ),
          );
        }),
        const SizedBox(height: 12),
        _CouponField(
          controller: couponController,
          isApplied: couponApplied,
          onApply: onApplyCoupon,
          onRemove: onRemoveCoupon,
        ),
        const SizedBox(height: 24),
        _PaymentSummary(
          cardCost: cardCost,
          discount: discount,
          subtotal: subtotal,
          total: total,
          couponApplied: couponApplied,
        ),
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 29,
              height: 29,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _RequestRadio(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

class _CouponField extends StatelessWidget {
  const _CouponField({
    required this.controller,
    required this.isApplied,
    required this.onApply,
    required this.onRemove,
  });

  final TextEditingController controller;
  final bool isApplied;
  final VoidCallback onApply;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'كوبون الخصم',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              SvgPicture.asset(_DiscountRequestAssets.coupon, width: 20),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: isApplied ? onRemove : onApply,
                child: Text(isApplied ? '[إزالة]' : 'تطبيق'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaymentSummary extends StatelessWidget {
  const _PaymentSummary({
    required this.cardCost,
    required this.discount,
    required this.subtotal,
    required this.total,
    required this.couponApplied,
  });

  final double cardCost;
  final double discount;
  final double subtotal;
  final double total;
  final bool couponApplied;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _SummaryRow(label: 'تكلفة الكارت', value: _money(cardCost)),
          const SizedBox(height: 12),
          _SummaryRow(
            label: 'مصاريف الشحن',
            value: 'مجاني',
            valueColor: const Color(0xFF1AB385),
          ),
          const SizedBox(height: 12),
          if (couponApplied) ...[
            _SummaryRow(
              label: 'كوبون الخصم',
              value: '-${_money(discount)}',
              valueColor: AppColors.accentRed,
            ),
            const SizedBox(height: 12),
          ],
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          _SummaryRow(label: 'المجموع الفرعي', value: _money(subtotal)),
          const SizedBox(height: 12),
          _SummaryRow(label: 'الإجمالي', value: _money(total), isTotal: true),
        ],
      ),
    );
  }

  String _money(double value) {
    if (value <= 0) {
      return '0 ريال';
    }
    return '${value.toStringAsFixed(2)} ريال';
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: valueColor ?? AppColors.title,
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          label,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isTotal ? AppColors.title : AppColors.textMuted,
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _RequestTextField extends StatelessWidget {
  const _RequestTextField({
    required this.label,
    required this.hint,
    required this.controller,
    this.textInputAction,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return _RequestFieldFrame(
      label: label,
      child: TextField(
        controller: controller,
        textInputAction: textInputAction,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSoft,
            fontSize: 14,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.title,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _RequestSelectField extends StatelessWidget {
  const _RequestSelectField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _RequestFieldFrame(
      label: label,
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(_DiscountRequestAssets.chevron, width: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestFieldFrame extends StatelessWidget {
  const _RequestFieldFrame({
    required this.label,
    required this.child,
    this.onTap,
  });

  final String label;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _RequestRadio extends StatelessWidget {
  const _RequestRadio({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}

class _RequestCircleButton extends StatelessWidget {
  const _RequestCircleButton({required this.child, required this.onTap});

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

class _DiscountRequestBottomBar extends StatelessWidget {
  const _DiscountRequestBottomBar({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D04060F),
            offset: Offset(0, 4),
            blurRadius: 60,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 55,
          width: double.infinity,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

class _PaymentResultDialog extends StatelessWidget {
  const _PaymentResultDialog({
    required this.success,
    required this.onClose,
    required this.onSupport,
    required this.onRetry,
  });

  final bool success;
  final VoidCallback onClose;
  final VoidCallback onSupport;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _RequestCircleButton(
              onTap: onClose,
              child: SvgPicture.asset(_DiscountRequestAssets.close, width: 24),
            ),
          ),
          const SizedBox(height: 8),
          Image.asset(
            success
                ? _DiscountRequestAssets.successImage
                : _DiscountRequestAssets.failedImage,
            width: success ? 119 : 130,
            height: success ? 119 : 130,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 18),
          Text(
            success ? 'تم الدفع بنجاح' : 'فشل عملية الدفع',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            success
                ? 'تم طلب البطاقة ، سوف يتم إستلامها في أقرب وقت ممكن'
                : 'يرجى التأكد من توافر رصيد كاف بطريقة الدفع و إعادة المحاولة مرة أخرى أو تغيير طريقة الدقع',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 24),
          if (success)
            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton(
                onPressed: onClose,
                child: const Text('موافق'),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSupport,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 55),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('الاتصال بالدعم'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('اعادة المحاولة'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PaymentMethodData {
  const _PaymentMethodData(this.title, this.icon);

  final String title;
  final IconData icon;
}
