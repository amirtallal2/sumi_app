class BookingProvider {
  const BookingProvider({
    required this.title,
    required this.description,
    required this.location,
    required this.distance,
    required this.tag,
    required this.isOpen,
    required this.category,
    required this.imagePath,
    required this.rating,
    this.isFeatured = false,
  });

  final String title;
  final String description;
  final String location;
  final String distance;
  final String tag;
  final bool isOpen;
  final String category;
  final String imagePath;
  final String rating;
  final bool isFeatured;
}

class BookServiceArgs {
  const BookServiceArgs({required this.provider});

  final BookingProvider provider;
}

const bookingCategories = <String>[
  'الكل',
  'صالونات التجميل',
  'مراكز التجميل',
  'الميكب أرتست',
  'منسقات المناسبات',
];

const bookingProviders = <BookingProvider>[
  BookingProvider(
    title: 'مركز اللوزه النسائي في الرياض',
    description:
        'يقدم الصالون مجموعة من الخدمات التي تحتاجها كل أنثى منها الباديكير والمناكير والحمام المغربي والمكياج.',
    location: 'العليا , الرياض',
    distance: '16.5 كم',
    tag: 'العناية بالشعر',
    isOpen: true,
    isFeatured: true,
    category: 'صالونات التجميل',
    imagePath: 'assets/images/home/hero_card_1.png',
    rating: '5.0',
  ),
  BookingProvider(
    title: 'صالون منال نجد الايطالي',
    description: 'جلسات سريعة للعناية وتجهيزات المناسبات بخدمة مرنة وحجز سريع.',
    location: 'العليا , الرياض',
    distance: '14.2 كم',
    tag: 'العناية بالشعر',
    isOpen: true,
    category: 'صالونات التجميل',
    imagePath: 'assets/images/home/hero_card_2.png',
    rating: '5.0',
  ),
  BookingProvider(
    title: 'مركز الاميرة العربي',
    description:
        'خدمات متكاملة للعناية بالبشرة والجلسات المنزلية مع فريق معتمد.',
    location: 'العليا , الرياض',
    distance: '11.8 كم',
    tag: 'العناية بالبشرة',
    isOpen: true,
    category: 'مراكز التجميل',
    imagePath: 'assets/images/home/hero_card_3.png',
    rating: '4.9',
  ),
  BookingProvider(
    title: 'خبيرة ميكب للمناسبات',
    description:
        'خدمة متخصصة في مكياج المناسبات والجلسات الخاصة مع منتجات احترافية وتجربة سريعة.',
    location: 'الرياض , العليا',
    distance: '9.2 كم',
    tag: 'الميكب أرتست',
    isOpen: true,
    category: 'الميكب أرتست',
    imagePath: 'assets/images/home/product_1.png',
    rating: '4.8',
  ),
];
