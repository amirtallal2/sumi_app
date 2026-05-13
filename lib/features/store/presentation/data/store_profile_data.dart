import 'package:flutter/material.dart';

class StoreDepartment {
  const StoreDepartment({required this.title, required this.imagePath});

  final String title;
  final String imagePath;
}

class StoreProfileFeature {
  const StoreProfileFeature({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
}

class StoreProfileSummary {
  const StoreProfileSummary({
    required this.name,
    required this.description,
    required this.rating,
    required this.trustLabel,
    required this.imagePath,
    required this.departments,
    required this.features,
  });

  final String name;
  final String description;
  final String rating;
  final String trustLabel;
  final String imagePath;
  final List<StoreDepartment> departments;
  final List<StoreProfileFeature> features;
}

class StoreFeedbackItem {
  const StoreFeedbackItem({
    required this.author,
    required this.comment,
    required this.likes,
    required this.dislikes,
    this.verifiedOrder = true,
  });

  final String author;
  final String comment;
  final int likes;
  final int dislikes;
  final bool verifiedOrder;
}

class StoreChatMessage {
  const StoreChatMessage({required this.text, required this.isFromStore});

  final String text;
  final bool isFromStore;
}

class StoreNotificationItem {
  const StoreNotificationItem({
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.isUnread,
    required this.isMessage,
    required this.avatarColor,
    this.avatarImagePath,
    this.unreadCount = 0,
    this.isOnline = false,
  });

  final String title;
  final String message;
  final String timeLabel;
  final bool isUnread;
  final bool isMessage;
  final Color avatarColor;
  final String? avatarImagePath;
  final int unreadCount;
  final bool isOnline;
}

const beautyStoreProfile = StoreProfileSummary(
  name: 'متجر الفن والجمال',
  description:
      'وصف بسيط عن المتجر هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى..',
  rating: '4.3',
  trustLabel: 'متجر موثوق به! معدل تقييم مرتفع',
  imagePath: 'assets/images/home/hero_card_3.png',
  departments: [
    StoreDepartment(
      title: 'العناية بالبشرة',
      imagePath: 'assets/images/home/product_1.png',
    ),
    StoreDepartment(
      title: 'المكياج',
      imagePath: 'assets/images/home/hero_card_1.png',
    ),
    StoreDepartment(
      title: 'الشعر',
      imagePath: 'assets/images/home/product_2.png',
    ),
    StoreDepartment(
      title: 'العطور',
      imagePath: 'assets/images/home/hero_card_4.png',
    ),
  ],
  features: [
    StoreProfileFeature(
      title: 'الدفع عند\nالاستلام',
      icon: Icons.payments_outlined,
      accentColor: Color(0xFF34B67A),
      backgroundColor: Color(0xFFF1FBF6),
    ),
    StoreProfileFeature(
      title: 'شحن آمن\nوسريع',
      icon: Icons.local_shipping_outlined,
      accentColor: Color(0xFF9A46D7),
      backgroundColor: Color(0xFFFAF6FE),
    ),
    StoreProfileFeature(
      title: 'إرجاع\nسهل',
      icon: Icons.assignment_return_outlined,
      accentColor: Color(0xFFF39B3D),
      backgroundColor: Color(0xFFFFF5EA),
    ),
    StoreProfileFeature(
      title: 'منتجات\nأصلية',
      icon: Icons.verified_outlined,
      accentColor: Color(0xFF4587F1),
      backgroundColor: Color(0xFFF2F7FF),
    ),
  ],
);

const storeFeedbackBreakdown = <(String, String)>[
  ('5', '4.7 الف'),
  ('4', '3.5 الف'),
  ('3', '2.1 الف'),
  ('2', '2.1 الف'),
  ('1', '1.0 الف'),
];

const storeFeedbackItems = <StoreFeedbackItem>[
  StoreFeedbackItem(
    author: 'سارة محمد',
    comment:
        'النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص ..',
    likes: 1400,
    dislikes: 260,
  ),
  StoreFeedbackItem(
    author: 'سارة محمد',
    comment:
        'النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص ..',
    likes: 1400,
    dislikes: 260,
  ),
  StoreFeedbackItem(
    author: 'سارة محمد',
    comment:
        'النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص ..',
    likes: 1400,
    dislikes: 260,
  ),
];

const storeChatMessages = <StoreChatMessage>[
  StoreChatMessage(
    text: 'مرحبا اشكرك انا فى انتظارك فى موعد الحجز',
    isFromStore: true,
  ),
  StoreChatMessage(
    text: 'مرحبا اشكرك انا فى انتظارك فى موعد الحجز',
    isFromStore: true,
  ),
  StoreChatMessage(
    text:
        'يمكن أن يتم تركيبه على أي تصميم دون مشكلة فلن يبدو وكأنه نص منسوخ، غير منظم، غير منسق',
    isFromStore: false,
  ),
  StoreChatMessage(text: 'يبدو وكأنه نص منسوخ، غير منظم', isFromStore: false),
  StoreChatMessage(
    text:
        'يمكن أن يتم تركيبه على أي تصميم دون مشكلة فلن يبدو وكأنه نص منسوخ، غير منظم، غير منسق',
    isFromStore: true,
  ),
];

const storeNotificationItems = <StoreNotificationItem>[
  StoreNotificationItem(
    title: 'متجر الفن والجمال',
    message:
        'مرحبا . شكرا لحجز طلبك لدينا نحن فى انتظار حضرتك فى الوقت المتفق عليه خلال الحجز ..',
    timeLabel: 'اليوم 2025/1/22 الساعة 04:11',
    isUnread: true,
    isMessage: true,
    avatarColor: Color(0xFFF5E2FF),
    avatarImagePath: 'assets/images/home/hero_card_3.png',
    unreadCount: 2,
    isOnline: true,
  ),
  StoreNotificationItem(
    title: 'صالون الاميرة',
    message:
        'مرحبا . شكرا لحجز طلبك لدينا نحن فى انتظار حضرتك فى الوقت المتفق عليه خلال الحجز 👋',
    timeLabel: 'اليوم 2025/1/22 الساعة 03:40',
    isUnread: true,
    isMessage: true,
    avatarColor: Color(0xFFFFEFE6),
    avatarImagePath: 'assets/images/home/avatar.png',
    isOnline: true,
  ),
  StoreNotificationItem(
    title: 'صالون قص الاظافر',
    message:
        'مرحبا . شكرا لحجز طلبك لدينا نحن فى انتظار حضرتك فى الوقت المتفق عليه خلال الحجز ..',
    timeLabel: 'اليوم 2025/1/21 الساعة 08:20',
    isUnread: false,
    isMessage: false,
    avatarColor: Color(0xFFF2F6FF),
    avatarImagePath: 'assets/images/home/hero_card_1.png',
  ),
];
