enum OnboardingArtworkVariant { fullBleedImage, gradientIllustration }

class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.assetPath,
    required this.buttonLabel,
    required this.artworkVariant,
    this.showSkipButton = false,
  });

  final String title;
  final String description;
  final String assetPath;
  final String buttonLabel;
  final OnboardingArtworkVariant artworkVariant;
  final bool showSkipButton;
}

const onboardingPages = <OnboardingPageData>[
  OnboardingPageData(
    title: 'جمالكِ بكل سهولة',
    description:
        'سومي يتيح للعملاء فرصة البحث عن الخدمات القريبة لمناطقهم وحجز '
        'المواعيد بسهولة ومعرفة أوقات العمل ، كما يتيح لهم معرفة قوائم '
        'الأسعار لتقديم خدمات جديدة دائما',
    assetPath: 'assets/images/onboarding_easy_beauty.png',
    buttonLabel: 'التالى',
    artworkVariant: OnboardingArtworkVariant.fullBleedImage,
    showSkipButton: true,
  ),
  OnboardingPageData(
    title: 'حجز زيارات منزلية!',
    description:
        'سومي يوفر لكِ فرصة حجز جميع خدماتك المنزلية من بيتك وأنتِ مطمئنة '
        'ولا تشيلي هم الزحمة وحرارة الشمس ، إحجزي الخدمة اللي تبيها',
    assetPath: 'assets/images/onboarding_home_visits.png',
    buttonLabel: 'التالى',
    artworkVariant: OnboardingArtworkVariant.gradientIllustration,
  ),
  OnboardingPageData(
    title: 'مشاهدة مقاطع فيديو',
    description:
        'سومي بوابة التقاء ومتابعة مجموعة مختارة من أروع مقاطع الفيديو '
        'ريلز المميزة لمشاهير التواصل الإجتماعي في عالم الموضة والجمال',
    assetPath: 'assets/images/onboarding_reels.png',
    buttonLabel: 'لنبدأ الآن',
    artworkVariant: OnboardingArtworkVariant.fullBleedImage,
  ),
];
