import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class StoreAddress {
  const StoreAddress({
    required this.country,
    required this.city,
    required this.street,
    required this.district,
    required this.houseNumber,
  });

  final String country;
  final String city;
  final String street;
  final String district;
  final String houseNumber;

  String get summary => '$street، $district، $city';
}

class StoredPaymentCard {
  const StoredPaymentCard({
    required this.holderName,
    required this.cardNumber,
    required this.expiry,
    required this.cvc,
    this.brand = 'MasterCard',
  });

  final String holderName;
  final String cardNumber;
  final String expiry;
  final String cvc;
  final String brand;

  String get last4 {
    final digits = cardNumber.replaceAll(' ', '');
    if (digits.isEmpty) {
      return '0000';
    }
    return digits.substring(math.max(0, digits.length - 4));
  }

  String get maskedNumber => '•••• •••• •••• $last4';
  String get title => '$brand $last4';
}

Future<StoreAddress?> showStoreAddressSheet(
  BuildContext context, {
  StoreAddress? initialAddress,
}) {
  return showModalBottomSheet<StoreAddress>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _AddressSheet(initialAddress: initialAddress),
  );
}

Future<StoredPaymentCard?> showPaymentCardSheet(
  BuildContext context, {
  StoredPaymentCard? initialCard,
}) {
  return showModalBottomSheet<StoredPaymentCard>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _PaymentCardSheet(initialCard: initialCard),
  );
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet({this.initialAddress});

  final StoreAddress? initialAddress;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  late final TextEditingController _countryController;
  late final TextEditingController _cityController;
  late final TextEditingController _streetController;
  late final TextEditingController _districtController;
  late final TextEditingController _houseNumberController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAddress;
    _countryController = TextEditingController(
      text: initial?.country ?? 'المملكة العربية السعودية',
    );
    _cityController = TextEditingController(text: initial?.city ?? 'الرياض');
    _streetController = TextEditingController(text: initial?.street ?? '');
    _districtController = TextEditingController(text: initial?.district ?? '');
    _houseNumberController = TextEditingController(
      text: initial?.houseNumber ?? '',
    );
  }

  @override
  void dispose() {
    _countryController.dispose();
    _cityController.dispose();
    _streetController.dispose();
    _districtController.dispose();
    _houseNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetHeader(
                title: 'اضافة عنوان جديد',
                onCancel: () => Navigator.of(context).pop(),
                onSubmit: _submit,
                submitLabel: 'اضافة',
              ),
              const SizedBox(height: 24),
              Text(
                'عنوان الشحن',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _SheetInput(
                label: 'الدولة  *',
                hint: 'الدولة',
                controller: _countryController,
              ),
              const SizedBox(height: 14),
              _SheetInput(
                label: 'المدينة *',
                hint: 'المدينة',
                controller: _cityController,
              ),
              const SizedBox(height: 14),
              _SheetInput(
                label: 'الشارع *',
                hint: 'الشارع',
                controller: _streetController,
              ),
              const SizedBox(height: 14),
              _SheetInput(
                label: 'الحي *',
                hint: 'الحي',
                controller: _districtController,
              ),
              const SizedBox(height: 14),
              _SheetInput(
                label: 'رقم المنزل *',
                hint: 'اضافة رقم المنزل',
                controller: _houseNumberController,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    Navigator.of(context).pop(
      StoreAddress(
        country: _countryController.text.trim(),
        city: _cityController.text.trim(),
        street: _streetController.text.trim(),
        district: _districtController.text.trim(),
        houseNumber: _houseNumberController.text.trim(),
      ),
    );
  }
}

class _PaymentCardSheet extends StatefulWidget {
  const _PaymentCardSheet({this.initialCard});

  final StoredPaymentCard? initialCard;

  @override
  State<_PaymentCardSheet> createState() => _PaymentCardSheetState();
}

class _PaymentCardSheetState extends State<_PaymentCardSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _numberController;
  late final TextEditingController _expiryController;
  late final TextEditingController _cvcController;
  String _selectedMethod = 'الدفع عن طريق البطاقة';

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCard;
    _nameController = TextEditingController(text: initial?.holderName ?? '');
    _numberController = TextEditingController(
      text: initial?.cardNumber ?? '1234 1234 1234',
    );
    _expiryController = TextEditingController(text: initial?.expiry ?? '');
    _cvcController = TextEditingController(text: initial?.cvc ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetHeader(
                title: 'اضافة طريقة الدفع',
                onCancel: () => Navigator.of(context).pop(),
                onSubmit: _submit,
                submitLabel: 'اضافة',
              ),
              const SizedBox(height: 24),
              Text(
                'معلومات الدفع',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.start,
                children: [
                  _PaymentMethodChip(
                    label: 'الدفع عن طريق البطاقة',
                    isSelected: _selectedMethod == 'الدفع عن طريق البطاقة',
                    onTap: () {
                      setState(() {
                        _selectedMethod = 'الدفع عن طريق البطاقة';
                      });
                    },
                  ),
                  _PaymentMethodChip(
                    label: 'PayPal',
                    isSelected: _selectedMethod == 'PayPal',
                    onTap: () {
                      setState(() {
                        _selectedMethod = 'PayPal';
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'بيانات البطاقة',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              _SheetInput(
                label: 'اسم حامل البطاقة',
                hint: 'الاسم بالكامل',
                controller: _nameController,
              ),
              const SizedBox(height: 14),
              _SheetInput(
                label: 'رقم البطاقة',
                hint: '1234 1234 1234',
                controller: _numberController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _SheetInput(
                      label: 'تاريخ انتهاء الصلاحية',
                      hint: 'مم / سنة',
                      controller: _expiryController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SheetInput(
                      label: 'رمز CVC',
                      hint: 'رمز CVC',
                      controller: _cvcController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    Navigator.of(context).pop(
      StoredPaymentCard(
        holderName: _nameController.text.trim(),
        cardNumber: _numberController.text.trim(),
        expiry: _expiryController.text.trim().isEmpty
            ? '12/2024'
            : _expiryController.text.trim(),
        cvc: _cvcController.text.trim(),
        brand: _selectedMethod == 'PayPal' ? 'PayPal' : 'MasterCard',
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.title,
    required this.onCancel,
    required this.onSubmit,
    required this.submitLabel,
  });

  final String title;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final String submitLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TextButton(onPressed: onCancel, child: const Text('الغاء')),
        const Spacer(),
        Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        FilledButton.tonal(
          onPressed: onSubmit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primarySurface,
            foregroundColor: AppColors.primary,
            minimumSize: const Size(74, 42),
          ),
          child: Text(submitLabel),
        ),
      ],
    );
  }
}

class _SheetInput extends StatelessWidget {
  const _SheetInput({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.title),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textAlign: TextAlign.right,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.placeholder),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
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
      ],
    );
  }
}

class _PaymentMethodChip extends StatelessWidget {
  const _PaymentMethodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
