import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/jobs_data.dart';

class JobDetailsScreen extends StatefulWidget {
  const JobDetailsScreen({super.key, required this.job});

  final JobListing job;

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  bool _saved = false;

  void _openApply() {
    Navigator.of(context).pushNamed(AppRoutes.jobApply, arguments: widget.job);
  }

  Future<void> _shareJob() async {
    final job = widget.job;
    await Clipboard.setData(
      ClipboardData(text: '${job.title}\n${job.salonName}\n${job.city}'),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ تفاصيل الوظيفة')));
  }

  void _openCompany() {
    Navigator.of(context).pushNamed(AppRoutes.storeProfile);
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final similarJobs = jobsListings.where((item) => item != job).take(2);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: _JobDetailsActions(
          onShare: _shareJob,
          onApply: _openApply,
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 13, 24, 28),
            children: [
              _JobDetailsHeader(
                saved: _saved,
                onBack: () => Navigator.of(context).maybePop(),
                onSave: () => setState(() => _saved = !_saved),
                onShare: _shareJob,
              ),
              const SizedBox(height: 24),
              _JobOverviewCard(job: job),
              const SizedBox(height: 18),
              _TextSection(
                title: 'عن الوظيفة',
                body: job.about ?? _defaultAbout,
              ),
              const SizedBox(height: 14),
              _BulletSection(
                title: 'المهام',
                items: _splitLines(job.tasks ?? _defaultTasks),
              ),
              const SizedBox(height: 14),
              _BulletSection(
                title: 'المهارات',
                items: _splitLines(job.skills ?? _defaultSkills),
              ),
              const SizedBox(height: 14),
              _CompanySection(job: job, onMore: _openCompany),
              const SizedBox(height: 22),
              _SimilarJobsSection(
                jobs: similarJobs.toList(growable: false),
                onOpen: (selectedJob) => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.jobDetails, arguments: selectedJob),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _defaultAbout =
    'نبحث عن مرشحة لديها اهتمام بخدمة العملاء وتقديم تجربة دقيقة في مجالات الجمال والعناية. سيتم تدريبك على المعايير الداخلية وأسلوب التعامل مع الطلبات الجديدة والحجوزات والمتابعة اليومية.';

const _defaultTasks =
    'استقبال العملاء وتنسيق المواعيد اليومية\nمتابعة تجهيز مساحة العمل والأدوات\nالتعاون مع فريق الصالون لضمان تجربة مريحة\nتحديث حالة الحجوزات والطلبات داخل التطبيق';

const _defaultSkills =
    'التواصل اللبق مع العميلات\nالالتزام بالمواعيد والعمل ضمن فريق\nمعرفة أولية بمجال الجمال أو التجميل\nالقدرة على التعلم السريع وتنظيم المهام';

List<String> _splitLines(String value) {
  return value
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList(growable: false);
}

class _JobDetailsHeader extends StatelessWidget {
  const _JobDetailsHeader({
    required this.saved,
    required this.onBack,
    required this.onSave,
    required this.onShare,
  });

  final bool saved;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            start: 0,
            top: 0,
            child: _RoundActionButton(
              icon: Icons.arrow_forward_rounded,
              onTap: onBack,
            ),
          ),
          Text(
            'تفاصيل الوظيفة',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 0,
            child: Row(
              children: [
                _RoundActionButton(
                  icon: saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: saved ? AppColors.primary : AppColors.title,
                  onTap: onSave,
                ),
                const SizedBox(width: 10),
                _RoundActionButton(
                  icon: Icons.ios_share_rounded,
                  onTap: onShare,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundActionButton extends StatelessWidget {
  const _RoundActionButton({
    required this.icon,
    required this.onTap,
    this.color = AppColors.title,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 55,
          height: 55,
          child: Icon(icon, color: color, size: 24),
        ),
      ),
    );
  }
}

class _JobOverviewCard extends StatelessWidget {
  const _JobOverviewCard({required this.job});

  final JobListing job;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3F3F3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _JobLogo(job: job, size: 74),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w800,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${job.details}\n${job.workMode}\n${job.level}',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              _InfoPill(icon: Icons.payments_outlined, label: job.salary),
              _InfoPill(icon: Icons.location_on_outlined, label: job.city),
              _InfoPill(icon: Icons.apartment_rounded, label: job.salonName),
            ],
          ),
        ],
      ),
    );
  }
}

class _JobLogo extends StatelessWidget {
  const _JobLogo({required this.job, required this.size});

  final JobListing job;
  final double size;

  @override
  Widget build(BuildContext context) {
    final logo = job.logoPath ?? job.imagePath;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: logo == null
          ? const Icon(Icons.work_outline_rounded, color: AppColors.primary)
          : Image.asset(logo, fit: BoxFit.contain),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 15),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(
              label,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TextSection extends StatelessWidget {
  const _TextSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      title: title,
      child: Text(
        body,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textMuted,
          height: 1.8,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _BulletSection extends StatelessWidget {
  const _BulletSection({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      title: title,
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.only(top: 8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        item,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                          height: 1.7,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

class _CompanySection extends StatelessWidget {
  const _CompanySection({required this.job, required this.onMore});

  final JobListing job;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return _SectionShell(
      title: 'عن المكان',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _JobLogo(job: job, size: 64),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.salonName,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      job.companyDetails ?? '${job.details}\n${job.workMode}',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (job.galleryImages.isNotEmpty) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                reverse: true,
                itemCount: job.galleryImages.length,
                separatorBuilder: (_, _) => const SizedBox(width: 9),
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      job.galleryImages[index],
                      width: 92,
                      height: 84,
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: onMore,
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
              label: const Text('عرض المزيد عن الشركة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimilarJobsSection extends StatelessWidget {
  const _SimilarJobsSection({required this.jobs, required this.onOpen});

  final List<JobListing> jobs;
  final ValueChanged<JobListing> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'وظائف مشابهة متاحه',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        ...jobs.map(
          (job) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SimilarJobCard(job: job, onTap: () => onOpen(job)),
          ),
        ),
      ],
    );
  }
}

class _SimilarJobCard extends StatelessWidget {
  const _SimilarJobCard({required this.job, required this.onTap});

  final JobListing job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF4F4F4)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/jobs/job_similar_photo.png',
                  width: 82,
                  height: 82,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w800,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      job.salonName,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      job.salary,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionShell extends StatelessWidget {
  const _SectionShell({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF4F4F4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _JobDetailsActions extends StatelessWidget {
  const _JobDetailsActions({required this.onShare, required this.onApply});

  final VoidCallback onShare;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(24, 12, 24, 18),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.ios_share_rounded, size: 19),
                label: const Text('شاركها'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 54),
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: onApply,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('قدم دلوقتي على الفرصه!'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
