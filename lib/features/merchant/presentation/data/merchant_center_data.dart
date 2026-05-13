import '../../../booking/presentation/data/booking_data.dart';

enum MerchantCenterTab { orders, services }

class MerchantCenterArgs {
  const MerchantCenterArgs({
    this.initialTab = MerchantCenterTab.orders,
    this.initialQuery = '',
  });

  final MerchantCenterTab initialTab;
  final String initialQuery;
}

enum MerchantOrderStatus { completed, reviewing, rejected, newClient, city }

class MerchantOrderRecord {
  const MerchantOrderRecord({
    required this.orderLabel,
    required this.category,
    required this.date,
    required this.status,
    this.customerName,
    this.customerPhone,
    this.avatarPath,
  });

  final String orderLabel;
  final String category;
  final String date;
  final MerchantOrderStatus status;
  final String? customerName;
  final String? customerPhone;
  final String? avatarPath;

  bool get hasCustomerProfile =>
      customerName != null && customerPhone != null && avatarPath != null;
}

extension MerchantOrderStatusUi on MerchantOrderStatus {
  String get label {
    switch (this) {
      case MerchantOrderStatus.completed:
        return 'تم تنفيذ الطلب';
      case MerchantOrderStatus.reviewing:
        return 'جاري المراجعة';
      case MerchantOrderStatus.rejected:
        return 'تم رفض الطلب';
      case MerchantOrderStatus.newClient:
        return 'عميل جديد';
      case MerchantOrderStatus.city:
        return 'الرياض';
    }
  }
}

const merchantOrders = <MerchantOrderRecord>[
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'تسويق',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.completed,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'تصميمات',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.reviewing,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'الاعلان',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.rejected,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'خدمات ماليه',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.completed,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'تسويق',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.reviewing,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'تصميمات',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.rejected,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'الاعلان',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.completed,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'خدمات ماليه',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.rejected,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'تسويق',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.reviewing,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'تصميمات',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.completed,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'الاعلان',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.rejected,
  ),
  MerchantOrderRecord(
    orderLabel: '4458144154',
    category: 'خدمات ماليه',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.reviewing,
  ),
  MerchantOrderRecord(
    orderLabel: 'خدمة عميل جديدة',
    category: 'الرياض',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.newClient,
    customerName: 'سالم التليدي',
    customerPhone: '(301) 580-7410',
    avatarPath: 'assets/images/home/hero_card_1.png',
  ),
  MerchantOrderRecord(
    orderLabel: 'خدمة عميل جديدة',
    category: 'الرياض',
    date: '2024 / 1 /24',
    status: MerchantOrderStatus.city,
    customerName: 'أيمن الحارثي',
    customerPhone: '(267) 739-6240',
    avatarPath: 'assets/images/home/hero_card_2.png',
  ),
];

class MerchantServiceRecord {
  const MerchantServiceRecord({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.location,
    required this.statusLabel,
    required this.imagePath,
    required this.rating,
    required this.isPublished,
  });

  final String title;
  final String subtitle;
  final String category;
  final String location;
  final String statusLabel;
  final String imagePath;
  final String rating;
  final bool isPublished;
}

final merchantServices = bookingProviders
    .map(
      (provider) => MerchantServiceRecord(
        title: provider.title,
        subtitle: provider.description,
        category: provider.category,
        location: provider.location,
        statusLabel: provider.isOpen ? 'منشورة' : 'بحاجة مراجعة',
        imagePath: provider.imagePath,
        rating: provider.rating,
        isPublished: provider.isOpen,
      ),
    )
    .toList(growable: false);
