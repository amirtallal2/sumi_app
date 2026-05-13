import 'package:flutter/foundation.dart';

import '../../../../app/app_routes.dart';
import '../../../community/presentation/data/community_data.dart';
import '../../../home/presentation/data/home_builder_assets.dart';
import '../../../store/presentation/screens/order_tracking_screen.dart';

class ProfileShortcut {
  const ProfileShortcut({
    required this.title,
    required this.subtitle,
    required this.routeName,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String routeName;
  final String icon;
}

class WalletTransaction {
  const WalletTransaction({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositive,
    this.routeName,
    this.routeArguments,
  });

  final String title;
  final String subtitle;
  final String amount;
  final bool isPositive;
  final String? routeName;
  final Object? routeArguments;
}

class DiscountCardOffer {
  const DiscountCardOffer({
    required this.title,
    required this.subtitle,
    required this.code,
    required this.discountLabel,
  });

  final String title;
  final String subtitle;
  final String code;
  final String discountLabel;
}

class WalletScreenArgs {
  const WalletScreenArgs({
    this.initialFilter = 'الكل',
    this.highlightTransactionTitle,
  });

  final String initialFilter;
  final String? highlightTransactionTitle;
}

class DiscountCardScreenArgs {
  const DiscountCardScreenArgs({
    this.initialCode,
    this.highlightHistory = false,
  });

  final String? initialCode;
  final bool highlightHistory;
}

class DiscountCardRequestArgs {
  const DiscountCardRequestArgs({
    required this.offerCode,
    required this.cardTitle,
    required this.priceLabel,
  });

  final String offerCode;
  final String cardTitle;
  final String priceLabel;

  bool get isFree => priceLabel == 'مجاني';
}

class DiscountCardDetailsArgs {
  const DiscountCardDetailsArgs({
    required this.offerCode,
    required this.cardTitle,
    required this.priceLabel,
    this.cardNumber = '1948165986241945',
    this.expiresAt = '2028/04/07',
    this.isActive = true,
  });

  final String offerCode;
  final String cardTitle;
  final String priceLabel;
  final String cardNumber;
  final String expiresAt;
  final bool isActive;
}

class HelpCenterScreenArgs {
  const HelpCenterScreenArgs({
    this.initialCategory = 'الكل',
    this.initialQuery = '',
    this.initialDraft,
    this.openComposerOnLoad = false,
  });

  final String initialCategory;
  final String initialQuery;
  final String? initialDraft;
  final bool openComposerOnLoad;
}

class HelpCenterFaq {
  const HelpCenterFaq({
    required this.question,
    required this.answer,
    required this.category,
  });

  final String question;
  final String answer;
  final String category;
}

class AppProfileSummary {
  const AppProfileSummary({
    required this.name,
    required this.bio,
    required this.avatarPath,
    required this.postsCount,
    required this.followersCount,
    required this.followingCount,
    this.phone = '0570151550',
    this.country = 'السعودية',
    this.language = 'اللغة العربية',
    this.city = 'الرياض',
  });

  final String name;
  final String bio;
  final String avatarPath;
  final String postsCount;
  final String followersCount;
  final String followingCount;
  final String phone;
  final String country;
  final String language;
  final String city;

  AppProfileSummary copyWith({
    String? name,
    String? bio,
    String? avatarPath,
    String? postsCount,
    String? followersCount,
    String? followingCount,
    String? phone,
    String? country,
    String? language,
    String? city,
  }) {
    return AppProfileSummary(
      name: name ?? this.name,
      bio: bio ?? this.bio,
      avatarPath: avatarPath ?? this.avatarPath,
      postsCount: postsCount ?? this.postsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      phone: phone ?? this.phone,
      country: country ?? this.country,
      language: language ?? this.language,
      city: city ?? this.city,
    );
  }
}

abstract final class ProfileUiText {
  static const helpCenterIntro =
      'اختر الموضوع الأقرب لمشكلتك، وستجد خطوات مختصرة ودقيقة بدل ترك الأزرار كعناصر شكلية بلا فائدة.';
}

const appProfile = AppProfileSummary(
  name: 'شمس الأميره',
  bio:
      'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى إضافة إلى زيادة عدد الحروف عرض المزيد',
  avatarPath: HomeBuilderAssets.avatar,
  postsCount: '26',
  followersCount: '24,27',
  followingCount: '237',
);

final profileSummaryNotifier = ValueNotifier<AppProfileSummary>(appProfile);

const profileShortcuts = <ProfileShortcut>[
  ProfileShortcut(
    title: 'طلباتي',
    subtitle: 'تتبع الطلبات الحالية',
    routeName: AppRoutes.orderTracking,
    icon: 'orders',
  ),
  ProfileShortcut(
    title: 'المحفظة',
    subtitle: 'رصيدك والتحويلات',
    routeName: AppRoutes.wallet,
    icon: 'wallet',
  ),
  ProfileShortcut(
    title: 'بطاقات الخصم',
    subtitle: 'العروض والأكواد',
    routeName: AppRoutes.discountCard,
    icon: 'discount',
  ),
  ProfileShortcut(
    title: 'خدمات التاجر',
    subtitle: 'مركز الطلبات والخدمات',
    routeName: AppRoutes.merchantCenter,
    icon: 'merchant',
  ),
  ProfileShortcut(
    title: 'مركز المساعدة',
    subtitle: 'أسئلة ودعم سريع',
    routeName: AppRoutes.helpCenter,
    icon: 'help',
  ),
  ProfileShortcut(
    title: 'مركز المبدعين',
    subtitle: 'حساب صانع محتوى',
    routeName: AppRoutes.creatorCenter,
    icon: 'creator',
  ),
];

const walletTransactions = <WalletTransaction>[
  WalletTransaction(
    title: 'استرداد من طلب متجر',
    subtitle: 'اليوم - 10:23 ص',
    amount: '+ 160 ر.س',
    isPositive: true,
    routeName: AppRoutes.orderTracking,
    routeArguments: OrderTrackingArgs(showDeliveredOnly: true),
  ),
  WalletTransaction(
    title: 'شحن رصيد سومي',
    subtitle: 'أمس - 8:10 م',
    amount: '+ 300 ر.س',
    isPositive: true,
  ),
  WalletTransaction(
    title: 'حجز خدمة منزلية',
    subtitle: 'منذ يومين',
    amount: '- 85 ر.س',
    isPositive: false,
    routeName: AppRoutes.booking,
    routeArguments: 'الكل',
  ),
  WalletTransaction(
    title: 'بطاقة خصم سومي',
    subtitle: 'منذ 4 أيام',
    amount: '- 25 ر.س',
    isPositive: false,
    routeName: AppRoutes.discountCard,
    routeArguments: DiscountCardScreenArgs(
      initialCode: 'STORE20',
      highlightHistory: true,
    ),
  ),
];

const discountCardOffers = <DiscountCardOffer>[
  DiscountCardOffer(
    title: 'بطاقة سومي الذهبية',
    subtitle: 'صالونات ومكياج ومنسقات مناسبات',
    code: 'SUMI25',
    discountLabel: 'خصم 25%',
  ),
  DiscountCardOffer(
    title: 'بطاقة العروس',
    subtitle: 'تجهيزات الزفاف والميكب أرتست',
    code: 'BRIDE15',
    discountLabel: 'خصم 15%',
  ),
  DiscountCardOffer(
    title: 'بطاقة المتجر',
    subtitle: 'على المنتجات المختارة من المتجر',
    code: 'STORE20',
    discountLabel: 'خصم 20%',
  ),
];

const helpCenterFaqs = <HelpCenterFaq>[
  HelpCenterFaq(
    question: 'كيف أستخدم كود الخصم داخل السلة؟',
    answer:
        'من داخل شاشة السلة أضف الكود في حقل كوبون الخصم ثم اضغط تطبيق. إذا كان الكود صالحًا سيظهر الخصم مباشرة في ملخص الطلب.',
    category: 'الدفع',
  ),
  HelpCenterFaq(
    question: 'كيف أسترجع مبلغ الطلب إلى المحفظة؟',
    answer:
        'أي طلب مسترد أو ملغي يمكن أن يعود إلى محفظتك مباشرة، وسيظهر كتاريخ حركة جديد داخل شاشة المحفظة.',
    category: 'الطلبات',
  ),
  HelpCenterFaq(
    question: 'كيف أتواصل مع الدعم بسرعة؟',
    answer:
        'يمكنك نسخ البريد أو رقم الدعم من شاشة مركز المساعدة وإرساله مباشرة. عند توفر تصميم أدق لقنوات التواصل سنربطها بنفس المسار.',
    category: 'الدعم',
  ),
  HelpCenterFaq(
    question: 'كيف أغيّر اللغة واتجاه التطبيق؟',
    answer:
        'التطبيق أصبح يحدد الاتجاه حسب اللغة تلقائيًا: العربي من اليمين والإنجليزي من اليسار، دون قلب يدوي للعناصر.',
    category: 'الحساب',
  ),
];

const profilePostReactions = ['60', '11', '34', '22'];
const profilePosts = communityProfilePosts;
const profileFollowers = communityFollowersEntries;
const profileFollowing = communityFollowingEntries;
const profileInterests = communityInterestsEntries;
