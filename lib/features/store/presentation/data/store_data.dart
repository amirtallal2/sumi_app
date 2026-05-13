import 'package:flutter/material.dart';

class StoreCategoryItem {
  const StoreCategoryItem({
    required this.title,
    required this.imagePath,
    this.backgroundColor = const Color(0xFFF6F2FC),
  });

  final String title;
  final String imagePath;
  final Color backgroundColor;
}

class StoreCollection {
  const StoreCollection({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.imagePath,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final String badge;
  final String imagePath;
  final Color accentColor;
}

class StoreColorChoice {
  const StoreColorChoice({required this.label, required this.color});

  final String label;
  final Color color;
}

class StoreReview {
  const StoreReview({
    required this.author,
    required this.date,
    required this.rating,
    required this.comment,
  });

  final String author;
  final String date;
  final String rating;
  final String comment;
}

class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.ratingCount,
    required this.stockLabel,
    required this.description,
    required this.badge,
    required this.imagePath,
    required this.galleryImages,
    required this.colors,
    required this.sizes,
    required this.overviewHighlights,
    required this.specifications,
    required this.reviews,
  });

  final String id;
  final String title;
  final String category;
  final String price;
  final String oldPrice;
  final String rating;
  final String ratingCount;
  final String stockLabel;
  final String description;
  final String badge;
  final String imagePath;
  final List<String> galleryImages;
  final List<StoreColorChoice> colors;
  final List<String> sizes;
  final List<String> overviewHighlights;
  final List<String> specifications;
  final List<StoreReview> reviews;
}

class StoreOrderItem {
  const StoreOrderItem({
    required this.product,
    required this.quantity,
    required this.size,
    required this.colorLabel,
  });

  final StoreProduct product;
  final int quantity;
  final String size;
  final String colorLabel;
}

class StoreOrderStep {
  const StoreOrderStep({
    required this.title,
    required this.subtitle,
    required this.isActive,
  });

  final String title;
  final String subtitle;
  final bool isActive;
}

class StoreOrder {
  const StoreOrder({
    required this.id,
    required this.createdAtLabel,
    required this.statusLabel,
    required this.statusColor,
    required this.addressSummary,
    required this.paymentMethod,
    required this.shippingLabel,
    required this.discountLabel,
    required this.subtotalLabel,
    required this.totalLabel,
    required this.items,
    required this.timeline,
    this.isDelivered = false,
  });

  final String id;
  final String createdAtLabel;
  final String statusLabel;
  final Color statusColor;
  final String addressSummary;
  final String paymentMethod;
  final String shippingLabel;
  final String discountLabel;
  final String subtotalLabel;
  final String totalLabel;
  final List<StoreOrderItem> items;
  final List<StoreOrderStep> timeline;
  final bool isDelivered;
}

const storeCategories = <StoreCategoryItem>[
  StoreCategoryItem(
    title: 'جاكيت',
    imagePath: 'assets/images/home/product_1.png',
    backgroundColor: Color(0xFFF7F1FD),
  ),
  StoreCategoryItem(
    title: 'أحذية',
    imagePath: 'assets/images/home/hero_card_4.png',
    backgroundColor: Color(0xFFFDF2F7),
  ),
  StoreCategoryItem(
    title: 'شنط',
    imagePath: 'assets/images/home/hero_card_3.png',
    backgroundColor: Color(0xFFF5F5FE),
  ),
  StoreCategoryItem(
    title: 'ملابس',
    imagePath: 'assets/images/home/product_2.png',
    backgroundColor: Color(0xFFFFF4EE),
  ),
];

const storeCollections = <StoreCollection>[
  StoreCollection(
    title: 'خصم حتى 40%',
    subtitle: 'على أساسيات الموضة المختارة لهذا الأسبوع',
    badge: 'عرض خاص',
    imagePath: 'assets/images/home/hero_card_3.png',
    accentColor: Color(0xFFE6D5FB),
  ),
  StoreCollection(
    title: 'منتجات جديدة',
    subtitle: 'ألوان وعروض مناسبة لتجديد إطلالتك',
    badge: 'جديد',
    imagePath: 'assets/images/home/hero_card_1.png',
    accentColor: Color(0xFFF0D7E7),
  ),
];

const _sharedReviews = <StoreReview>[
  StoreReview(
    author: 'محمد خالد',
    date: '23 يناير 2022',
    rating: '5.0',
    comment:
        'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربي.',
  ),
  StoreReview(
    author: 'علي طه',
    date: '23 يناير 2022',
    rating: '4.3',
    comment:
        'المنتج عملي جدًا والخامة ممتازة، كما أن المقاس مناسب والوصف قريب من المنتج الحقيقي.',
  ),
  StoreReview(
    author: 'عمر ناصر',
    date: '23 يناير 2022',
    rating: '3.4',
    comment:
        'التغليف جيد والشحن سريع، لكنني كنت أفضّل خيارات ألوان إضافية ومقاسات أكثر تنوعًا.',
  ),
];

const storeProducts = <StoreProduct>[
  StoreProduct(
    id: 'beauty-1',
    title: 'عنوان او اسم المنتج المعروض',
    category: 'تصنيف المنتج',
    price: '86.00 ريال',
    oldPrice: '120.00 ريال',
    rating: '4.5',
    ratingCount: '4220 تقييمًا و 241 تعليقًا',
    stockLabel: '673 في المخزون',
    description:
        'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص من مولد النص العربي.',
    badge: 'الأفضل مبيعًا',
    imagePath: 'assets/images/home/product_1.png',
    galleryImages: [
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
    ],
    colors: [
      StoreColorChoice(label: 'أخضر', color: Color(0xFF5B7C49)),
      StoreColorChoice(label: 'وردي', color: Color(0xFFD189A0)),
      StoreColorChoice(label: 'أسود', color: Color(0xFF161616)),
      StoreColorChoice(label: 'ذهبي', color: Color(0xFFD4AF59)),
    ],
    sizes: ['S', 'M', 'L', 'XL', '2XL'],
    overviewHighlights: [
      'الوصف : هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة.',
      'حول المنتج',
      'ضمان الرضا بنسبة 100%',
      'المنتج الأكثر مبيعًا',
    ],
    specifications: [
      'الخامة الخارجية ناعمة ومناسبة للاستخدام اليومي.',
      'مقاس المنتج ثابت ويُنصح باختيار المقاس المعتاد.',
      'قابل للتنظيف السريع ويحتفظ باللون لفترة طويلة.',
      'مصمم ليوفر راحة أثناء الاستخدام اليومي.',
    ],
    reviews: _sharedReviews,
  ),
  StoreProduct(
    id: 'beauty-2',
    title: 'مولد النص التلقائي لعرض اسم المنتجات',
    category: 'العناية بالشعر',
    price: '94.00 ريال',
    oldPrice: '130.00 ريال',
    rating: '4.3',
    ratingCount: '678 تقييمًا',
    stockLabel: '318 في المخزون',
    description:
        'خيار عملي للاستخدام المتكرر مع خامة عالية الجودة وتفاصيل مريحة في الاستعمال اليومي.',
    badge: 'جديد',
    imagePath: 'assets/images/home/product_2.png',
    galleryImages: [
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
    ],
    colors: [
      StoreColorChoice(label: 'بنفسجي', color: Color(0xFF8B61C6)),
      StoreColorChoice(label: 'أبيض', color: Color(0xFFF2F3F5)),
      StoreColorChoice(label: 'رمادي', color: Color(0xFF8D96A0)),
    ],
    sizes: ['M', 'L', 'XL', '2XL'],
    overviewHighlights: [
      'الوصف : تصميم خفيف ومناسب للحركة اليومية.',
      'حول المنتج',
      'خامة ناعمة ومقاومة للتلف',
      'مناسب للهدايا والعروض الموسمية',
    ],
    specifications: [
      'يناسب الاستخدام اليومي أو المناسبات البسيطة.',
      'يوفر ثباتًا جيدًا مع مقاس مريح.',
      'ألوان ثابتة وتفاصيل تشطيب نظيفة.',
    ],
    reviews: _sharedReviews,
  ),
  StoreProduct(
    id: 'beauty-3',
    title: 'منتج تجميلي بإصدار محدود',
    category: 'العطور',
    price: '160.00 ريال',
    oldPrice: '210.00 ريال',
    rating: '4.8',
    ratingCount: '535 تقييمًا',
    stockLabel: '87 في المخزون',
    description:
        'إصدار محدود يجمع بين الجودة واللمسة الفاخرة مع تفاصيل مناسبة للهدايا والمناسبات.',
    badge: 'عرض خاص',
    imagePath: 'assets/images/home/product_1.png',
    galleryImages: [
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
      'assets/images/home/product_1.png',
      'assets/images/home/product_2.png',
    ],
    colors: [
      StoreColorChoice(label: 'عنابي', color: Color(0xFF7E2A3B)),
      StoreColorChoice(label: 'بيج', color: Color(0xFFE8D7C3)),
      StoreColorChoice(label: 'أسود', color: Color(0xFF161616)),
    ],
    sizes: ['S', 'M', 'L'],
    overviewHighlights: [
      'الوصف : مناسب للهدايا والعروض الخاصة.',
      'حول المنتج',
      'رائحة ثابتة وتصميم أنيق',
      'يوفر تجربة فاخرة للمستخدم',
    ],
    specifications: [
      'تفاصيل تشطيب عالية الجودة.',
      'خامات مختارة بعناية للاستخدام الطويل.',
      'مناسب للإهداء أو العرض داخل الباقات.',
    ],
    reviews: _sharedReviews,
  ),
];

final storeOrders = <StoreOrder>[
  StoreOrder(
    id: '4545084925',
    createdAtLabel: 'اليوم',
    statusLabel: 'قيد التوصيل',
    statusColor: Color(0xFF1AB385),
    addressSummary: 'عنواني الاساسي حاليا المضاف مسبقا..',
    paymentMethod: 'MasterCard 6568',
    shippingLabel: 'مجاني',
    discountLabel: '-8.00 ريال',
    subtotalLabel: '190.15 ريال',
    totalLabel: '190.15 ريال',
    items: [
      StoreOrderItem(
        product: storeProducts[0],
        quantity: 1,
        size: '2XL',
        colorLabel: 'أخضر',
      ),
      StoreOrderItem(
        product: storeProducts[1],
        quantity: 1,
        size: 'XL',
        colorLabel: 'بنفسجي',
      ),
      StoreOrderItem(
        product: storeProducts[2],
        quantity: 1,
        size: 'M',
        colorLabel: 'عنابي',
      ),
    ],
    timeline: [
      StoreOrderStep(
        title: 'تم تنفيذ الطلب',
        subtitle: 'تم مراجعة طلبك بنجاح',
        isActive: true,
      ),
      StoreOrderStep(
        title: 'جاري مراجعة الطلب',
        subtitle: 'متوقع الشحن فى 23 ديسمبر 2023',
        isActive: true,
      ),
      StoreOrderStep(
        title: 'تم شحن الطلب',
        subtitle: 'متوقع التوصيل فى 23 ديسمبر 2023',
        isActive: true,
      ),
      StoreOrderStep(
        title: 'تم توصيل الطلب بنجاح',
        subtitle: 'اضغط هنا لمعاينة الحالة المكتملة',
        isActive: false,
      ),
    ],
  ),
  StoreOrder(
    id: '4545084801',
    createdAtLabel: 'منذ 3 أيام',
    statusLabel: 'تم التوصيل',
    statusColor: Color(0xFF9A46D7),
    addressSummary: 'حي الياسمين - الرياض',
    paymentMethod: 'Apple Pay',
    shippingLabel: 'مجاني',
    discountLabel: '-12.00 ريال',
    subtotalLabel: '246.00 ريال',
    totalLabel: '234.00 ريال',
    isDelivered: true,
    items: [
      StoreOrderItem(
        product: storeProducts[2],
        quantity: 1,
        size: 'L',
        colorLabel: 'عنابي',
      ),
      StoreOrderItem(
        product: storeProducts[0],
        quantity: 2,
        size: 'XL',
        colorLabel: 'أسود',
      ),
    ],
    timeline: [
      StoreOrderStep(
        title: 'تم تنفيذ الطلب',
        subtitle: 'تم مراجعة طلبك بنجاح',
        isActive: true,
      ),
      StoreOrderStep(
        title: 'جاري مراجعة الطلب',
        subtitle: 'تم تجهيز الشحنة',
        isActive: true,
      ),
      StoreOrderStep(
        title: 'تم شحن الطلب',
        subtitle: 'خرج الطلب مع شركة الشحن',
        isActive: true,
      ),
      StoreOrderStep(
        title: 'تم توصيل الطلب بنجاح',
        subtitle: 'يمكنك الآن تقييم المنتجات',
        isActive: true,
      ),
    ],
  ),
  StoreOrder(
    id: '4545084707',
    createdAtLabel: 'منذ أسبوع',
    statusLabel: 'قيد التحضير',
    statusColor: Color(0xFFFEAA43),
    addressSummary: 'النرجس - الرياض',
    paymentMethod: 'الدفع عند الاستلام',
    shippingLabel: '15.00 ريال',
    discountLabel: '-0.00 ريال',
    subtotalLabel: '94.00 ريال',
    totalLabel: '109.00 ريال',
    items: [
      StoreOrderItem(
        product: storeProducts[1],
        quantity: 1,
        size: 'L',
        colorLabel: 'أبيض',
      ),
    ],
    timeline: [
      StoreOrderStep(
        title: 'تم تنفيذ الطلب',
        subtitle: 'تم استلام الطلب بنجاح',
        isActive: true,
      ),
      StoreOrderStep(
        title: 'جاري مراجعة الطلب',
        subtitle: 'نقوم بتأكيد بيانات الشحن',
        isActive: true,
      ),
      StoreOrderStep(
        title: 'تم شحن الطلب',
        subtitle: 'بانتظار استلام شركة الشحن للطلب',
        isActive: false,
      ),
      StoreOrderStep(
        title: 'تم توصيل الطلب بنجاح',
        subtitle: 'سيظهر هنا بعد اكتمال التوصيل',
        isActive: false,
      ),
    ],
  ),
];

StoreProduct get defaultStoreProduct => storeProducts.first;

StoreOrder get defaultStoreOrder => storeOrders.first;

StoreProduct storeProductById(String? id) {
  return storeProducts.where((product) => product.id == id).firstOrNull ??
      defaultStoreProduct;
}

StoreOrder storeOrderById(String? id) {
  return storeOrders.where((order) => order.id == id).firstOrNull ??
      defaultStoreOrder;
}

StoreProduct homePreviewProduct(int index) {
  return storeProducts[index % storeProducts.length];
}
