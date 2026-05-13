class JobListing {
  const JobListing({
    required this.title,
    required this.salary,
    required this.salonName,
    required this.city,
    required this.details,
    required this.workMode,
    required this.level,
    this.imagePath,
    this.heroImagePath,
    this.iconAsset,
    this.logoPath,
    this.galleryImages = const [],
    this.helper,
    this.category = 'تجميل',
    this.about,
    this.tasks,
    this.skills,
    this.companyDetails,
  });

  final String title;
  final String salary;
  final String salonName;
  final String city;
  final String details;
  final String workMode;
  final String level;
  final String? imagePath;
  final String? heroImagePath;
  final String? iconAsset;
  final String? logoPath;
  final List<String> galleryImages;
  final String? helper;
  final String category;
  final String? about;
  final String? tasks;
  final String? skills;
  final String? companyDetails;
}

enum JobApplicationStatus { accepted, rejected, pending }

class JobApplicationEntry {
  const JobApplicationEntry({
    required this.job,
    required this.status,
    required this.statusMessage,
    required this.reasonTitle,
    required this.reasonLines,
    this.companyName,
  });

  final JobListing job;
  final JobApplicationStatus status;
  final String statusMessage;
  final String reasonTitle;
  final List<String> reasonLines;
  final String? companyName;
}

class JobApplicationChatMessage {
  const JobApplicationChatMessage({required this.text, required this.isMine});

  final String text;
  final bool isMine;
}

const jobsFilters = <String>['الكل', 'مناسبة لك', 'تجميل', 'ميكب', 'تصميم'];

const jobsListings = <JobListing>[
  JobListing(
    title: 'مطلوب موظفة للعمل في صالون تجميل',
    salary: 'الراتب الأساسي : قابل للتفاوض',
    salonName: 'صالون الأميرة للتجميل',
    city: 'الرياض',
    details: 'السعودية . الرياض · منذ ٥ أشهر · أكثر من 14 متقدم',
    workMode: 'الدوام من مقر الشركة  دوام كامل',
    level: 'المستوي المطلوب مبتدأ',
    imagePath: 'assets/images/jobs/jobs_logo.png',
    heroImagePath: 'assets/images/jobs/jobs_hero.png',
    logoPath: 'assets/images/jobs/job_apply_logo.png',
    galleryImages: [
      'assets/images/jobs/job_gallery_1.png',
      'assets/images/jobs/job_gallery_2.png',
      'assets/images/jobs/job_gallery_3.png',
      'assets/images/jobs/job_gallery_4.png',
    ],
    about:
        'تبحث حالاً حاليًا عن مصمم منتجات أول للعمل مع فريق تصميم المنتجات لدينا! يتحمل مصممو المنتجات مسؤولية تصميم وتنفيذ جميع التجارب التي يمر بها المستخدم عند التفاعل مع منتجاتنا الرقمية.',
    tasks:
        'تصميمات موجهة للمستخدم : فهم متطلبات العمل وردود أفعال المستخدمين\nإنشاء تدفقات المستخدم : تصميم الإطارات السلكية، النماذج الأولية، والنماذج\nالتعاون مع المصممين والباحثين : جمع تعليقات المستخدمين وإجراء اختبارات المستخدم\nالتعاون مع الفرق المختلفة : الشراكة مع فرق المنتج، الهندسة، والأعمال لضمان التكامل\nتحسين تجربة المستخدم : دمج تعليقات العملاء ومقاييس الاستخدام ونتائج الاختبارات في التصميم لتحسين التجربة',
    skills:
        'خبرة أكثر من 3 سنوات من الخبرة في تصميم المنتجات أو تجربة المستخدم\nخبرة في التصميم عبر منصات متعددة والعمل مع فرق تقنية\nمحفظة (2+ دراسات حالة) تبرز مشاريع متعددة ومساهماتك المباشرة\nخبرة في تفضيل المكونات القابلة لإعادة الاستخدام، أنظمة التصميم',
    companyDetails:
        'السعودية . الرياض · منذ ٥ أشهر · أكثر من 14 متقدم\nالدوام من مقر الشركة  دوام كامل\nالمستوي المطلوب مبتدأ',
    category: 'تجميل',
  ),
  JobListing(
    title: 'مطلوب موظفة للعمل في صالون تجميل',
    salary: 'الراتب الأساسي : 8900 ريال',
    salonName: 'صالون الأميرة للتجميل',
    city: 'الرياض',
    details: 'السعودية . الرياض · منذ ٥ أشهر · أكثر من 14 متقدم',
    workMode: 'الدوام من مقر الشركة  دوام كامل',
    level: 'المستوي المطلوب مبتدأ',
    imagePath: 'assets/images/jobs/jobs_logo.png',
    logoPath: 'assets/images/jobs/job_apply_logo.png',
    helper: 'وظيفة تناسبك بناءً على بياناتك الشخصية واهتماماتك',
    category: 'مناسبة لك',
  ),
  JobListing(
    title: 'خبيرة ميكب للعمل الحر',
    salary: 'الراتب الأساسي : 4600 ريال',
    salonName: 'مركز الجمال السريع',
    city: 'الرياض',
    details: 'السعودية . الرياض · منذ ٣ أشهر · أكثر من 10 متقدم',
    workMode: 'الدوام من مقر الشركة  دوام جزئي',
    level: 'المستوي المطلوب متوسط',
    imagePath: 'assets/images/jobs/jobs_logo.png',
    category: 'ميكب',
  ),
  JobListing(
    title: 'منسقة مناسبات ومحتوى بصري',
    salary: 'الراتب الأساسي : قابل للتفاوض',
    salonName: 'استديو لمسة حدث',
    city: 'جدة',
    details: 'السعودية . جدة · منذ شهر · أكثر من 18 متقدم',
    workMode: 'الدوام من مقر الشركة  دوام كامل',
    level: 'المستوي المطلوب مبتدأ',
    imagePath: 'assets/images/jobs/jobs_logo.png',
    category: 'تصميم',
  ),
];

final jobApplicationEntries = <JobApplicationEntry>[
  JobApplicationEntry(
    job: jobsListings.first,
    status: JobApplicationStatus.accepted,
    statusMessage: 'تم قبول طلبك. ستتواصل معك الشركة لإتمام إجراءات المقابلة..',
    reasonTitle: 'سبب الموافقة على طلبك',
    reasonLines: const ['مستوى خبرتك يوافق متطلبات الشركة'],
  ),
  JobApplicationEntry(
    job: jobsListings[1],
    status: JobApplicationStatus.rejected,
    statusMessage: 'تم رفض طلبك. يبدو أن بياناتك لا تتوافق مع متطلبات الشركة',
    reasonTitle: 'سبب الرفض',
    reasonLines: const [
      'تم قبول العدد المطلوب',
      'ملفك الشخصي لا يتوافق مع متطلبات الشركة',
      'مستوى خبرتك غير مناسب',
      'تعملين في مجال مختلف عن المطلوب',
    ],
  ),
  JobApplicationEntry(
    job: jobsListings[3],
    status: JobApplicationStatus.pending,
    statusMessage: 'جاري مراجعة طلبك',
    reasonTitle: 'حالة الطلب',
    reasonLines: const ['سيتم تحديث حالة الطلب فور انتهاء مراجعة الشركة'],
    companyName: 'شركة الأمانة لتصميم المواقع',
  ),
];

const defaultJobApplicationChat = <JobApplicationChatMessage>[
  JobApplicationChatMessage(
    text: 'مرحبا أشكرك، أنا في انتظارك في موعد الحجز',
    isMine: true,
  ),
  JobApplicationChatMessage(
    text: 'مرحبا أشكرك، أنا في انتظارك في موعد الحجز',
    isMine: true,
  ),
  JobApplicationChatMessage(
    text:
        'يمكن أن يتم تركيبه على أي تصميم دون مشكلة فلن يبدو وكأنه نص منسوخ، غير منظم، غير منسق',
    isMine: false,
  ),
  JobApplicationChatMessage(
    text: 'يبدو وكأنه نص منسوخ، غير منظم',
    isMine: false,
  ),
  JobApplicationChatMessage(
    text:
        'يمكن أن يتم تركيبه على أي تصميم دون مشكلة فلن يبدو وكأنه نص منسوخ، غير منظم، غير منسق',
    isMine: false,
  ),
];
