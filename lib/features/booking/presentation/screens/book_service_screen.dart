import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/screens/community_shared.dart';
import '../data/booking_data.dart';
import '../../../store/presentation/screens/store_message_screen.dart';

class BookServiceScreen extends StatefulWidget {
  const BookServiceScreen({super.key, required this.provider});

  final BookingProvider provider;

  @override
  State<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends State<BookServiceScreen> {
  final TextEditingController _notesController = TextEditingController();
  String _selectedDate = 'اليوم';
  String _selectedTime = '6:00 م';
  String _selectedPackage = 'الباقة الأساسية';
  String _selectedVisitType = 'داخل الصالون';

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final packagePrice = _priceForPackage(_selectedPackage);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      bottomNavigationBar: const CommunityBottomNavigation(
        currentTab: CommunityNavTab.services,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Row(
                children: [
                  const CommunityBackButton(),
                  const Spacer(),
                  Text(
                    'احجز الخدمة',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 38),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 104),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                provider.title,
                                textAlign: TextAlign.right,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: AppColors.title,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                provider.location,
                                textAlign: TextAlign.right,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.textMuted,
                                      fontSize: 12,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            provider.imagePath,
                            width: 82,
                            height: 82,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SelectionCard(
                    title: 'اختيار اليوم',
                    values: const ['اليوم', 'غدًا', 'الجمعة', 'السبت'],
                    selectedValue: _selectedDate,
                    onSelected: (value) =>
                        setState(() => _selectedDate = value),
                  ),
                  const SizedBox(height: 12),
                  _SelectionCard(
                    title: 'اختيار الوقت',
                    values: const ['4:00 م', '6:00 م', '8:00 م', '10:00 م'],
                    selectedValue: _selectedTime,
                    onSelected: (value) =>
                        setState(() => _selectedTime = value),
                  ),
                  const SizedBox(height: 12),
                  _SelectionCard(
                    title: 'الباقة المناسبة',
                    values: const [
                      'الباقة الأساسية',
                      'الباقة الكاملة',
                      'جلسة سريعة',
                    ],
                    selectedValue: _selectedPackage,
                    onSelected: (value) =>
                        setState(() => _selectedPackage = value),
                  ),
                  const SizedBox(height: 12),
                  _SelectionCard(
                    title: 'نوع الزيارة',
                    values: const ['داخل الصالون', 'زيارة منزلية'],
                    selectedValue: _selectedVisitType,
                    onSelected: (value) =>
                        setState(() => _selectedVisitType = value),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ملاحظاتك',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _notesController,
                          textAlign: TextAlign.right,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'أضيفي أي تفاصيل مهمة قبل تأكيد الحجز',
                            filled: true,
                            fillColor: AppColors.cardBackground,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ملخص الحجز',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 12),
                        _SummaryRow(label: 'الباقة', value: _selectedPackage),
                        _SummaryRow(
                          label: 'نوع الزيارة',
                          value: _selectedVisitType,
                        ),
                        _SummaryRow(label: 'اليوم', value: _selectedDate),
                        _SummaryRow(label: 'الوقت', value: _selectedTime),
                        _SummaryRow(
                          label: 'السعر المتوقع',
                          value: packagePrice,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => _showBookingSuccessSheet(provider),
                    child: const Text('تأكيد الحجز'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _priceForPackage(String packageName) {
    switch (packageName) {
      case 'الباقة الكاملة':
        return '320 ر.س';
      case 'جلسة سريعة':
        return '140 ر.س';
      default:
        return '220 ر.س';
    }
  }

  Future<void> _showBookingSuccessSheet(BookingProvider provider) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
                  'تم إرسال طلب الحجز',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تم إرسال طلبك إلى ${provider.title} يوم $_selectedDate الساعة $_selectedTime. يمكنك الآن متابعة التفاصيل أو مراسلة مقدم الخدمة مباشرة.',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SummaryRow(label: 'الباقة', value: _selectedPackage),
                      _SummaryRow(
                        label: 'نوع الزيارة',
                        value: _selectedVisitType,
                      ),
                      _SummaryRow(
                        label: 'التكلفة المتوقعة',
                        value: _priceForPackage(_selectedPackage),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(this.context).pushNamed(
                      AppRoutes.storeMessage,
                      arguments: StoreMessageArgs(
                        initialMessage:
                            'مرحبًا، تم إرسال طلب حجز لخدمة ${provider.title} يوم $_selectedDate الساعة $_selectedTime وأرغب في تأكيد التفاصيل.',
                      ),
                    );
                  },
                  child: const Text('محادثة مقدم الخدمة'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(this.context).maybePop();
                  },
                  child: const Text('العودة لقائمة الحجوزات'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SelectionCard extends StatelessWidget {
  const _SelectionCard({
    required this.title,
    required this.values,
    required this.selectedValue,
    required this.onSelected,
  });

  final String title;
  final List<String> values;
  final String selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.start,
            spacing: 8,
            runSpacing: 8,
            children: values
                .map(
                  (value) => ChoiceChip(
                    label: Text(value),
                    selected: value == selectedValue,
                    onSelected: (_) => onSelected(value),
                    selectedColor: AppColors.primarySurface,
                    labelStyle: TextStyle(
                      color: value == selectedValue
                          ? AppColors.primary
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
