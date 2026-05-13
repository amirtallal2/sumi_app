import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/jobs_data.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  String _selectedFilter = jobsFilters.first;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController()
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<JobListing> get _visibleJobs {
    Iterable<JobListing> results = jobsListings;
    if (_selectedFilter == 'مناسبة لك') {
      results = results.where((job) => job.helper != null);
    } else if (_selectedFilter != 'الكل') {
      results = results.where((job) => job.category == _selectedFilter);
    }

    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      results = results.where((job) {
        return job.title.contains(query) ||
            job.city.contains(query) ||
            job.salonName.contains(query) ||
            job.category.contains(query);
      });
    }
    return results.toList(growable: false);
  }

  void _openJob(JobListing job) {
    Navigator.of(context).pushNamed(AppRoutes.jobDetails, arguments: job);
  }

  @override
  Widget build(BuildContext context) {
    final featuredJob = jobsListings.first;
    final visibleJobs = _visibleJobs;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _JobsHeader(
                onBack: () => Navigator.of(context).maybePop(),
                onApplications: () =>
                    Navigator.of(context).pushNamed(AppRoutes.jobApplications),
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 34),
                  children: [
                    _SearchField(controller: _searchController),
                    const SizedBox(height: 14),
                    _ProfileCompletionNotice(
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.profileEdit),
                    ),
                    const SizedBox(height: 18),
                    _FeaturedJobCard(
                      job: featuredJob,
                      onTap: () => _openJob(featuredJob),
                    ),
                    const SizedBox(height: 16),
                    _FilterRow(
                      selected: _selectedFilter,
                      onSelected: (filter) =>
                          setState(() => _selectedFilter = filter),
                    ),
                    const SizedBox(height: 16),
                    if (visibleJobs.isEmpty)
                      const _EmptyJobs()
                    else
                      ...visibleJobs.map(
                        (job) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _JobListingCard(
                            job: job,
                            onTap: () => _openJob(job),
                          ),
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

class _JobsHeader extends StatelessWidget {
  const _JobsHeader({required this.onBack, required this.onApplications});

  final VoidCallback onBack;
  final VoidCallback onApplications;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            start: 24,
            top: 13,
            child: _RoundIconButton(
              icon: Icons.arrow_forward_rounded,
              onTap: onBack,
            ),
          ),
          PositionedDirectional(
            end: 24,
            top: 13,
            child: _RoundIconButton(
              icon: Icons.assignment_turned_in_outlined,
              onTap: onApplications,
            ),
          ),
          Text(
            'وظائف شاغرة',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
              height: 1.39,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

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
          child: Icon(icon, color: AppColors.title, size: 24),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: 'ابحثي عن وظيفة أو مدينة',
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textSoft,
          fontSize: 13,
        ),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSoft),
        filled: true,
        fillColor: const Color(0xFFF8F9FB),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _ProfileCompletionNotice extends StatelessWidget {
  const _ProfileCompletionNotice({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_search_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'يرجى استكمال ملفك الشخصي أولاً قبل التقديم إلى الوظيفة',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.primary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedJobCard extends StatelessWidget {
  const _FeaturedJobCard({required this.job, required this.onTap});

  final JobListing job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = job.heroImagePath;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF6F6F6)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: image == null
              ? const SizedBox(height: 221)
              : Image.asset(
                  image,
                  height: 221,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        reverse: true,
        itemCount: jobsFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = jobsFilters[index];
          final isSelected = filter == selected;
          return ChoiceChip(
            label: Text(filter),
            selected: isSelected,
            selectedColor: AppColors.primarySurface,
            backgroundColor: const Color(0xFFF8F9FB),
            side: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
            ),
            labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isSelected ? AppColors.primary : AppColors.textMuted,
              fontWeight: FontWeight.w800,
            ),
            onSelected: (_) => onSelected(filter),
          );
        },
      ),
    );
  }
}

class _JobListingCard extends StatelessWidget {
  const _JobListingCard({required this.job, required this.onTap});

  final JobListing job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF6F6F6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (job.helper != null) ...[
              Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF1ED29C),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      job.helper!,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF1ED29C),
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 22, color: Color(0xFFF8F8F8)),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _JobLogo(job: job, size: 72),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.title,
                          fontWeight: FontWeight.w800,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${job.details}\n${job.workMode}\n${job.level}',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 8,
                          height: 1.75,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                _JobInfoChip(label: job.salary, icon: Icons.payments_outlined),
                _JobInfoChip(label: job.city, icon: Icons.location_on_outlined),
                _JobInfoChip(
                  label: job.salonName,
                  icon: Icons.apartment_rounded,
                ),
              ],
            ),
          ],
        ),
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
        color: const Color(0xFFF6F6F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: logo == null
          ? const Icon(Icons.work_outline_rounded, color: AppColors.primary)
          : Image.asset(logo, fit: BoxFit.contain),
    );
  }
}

class _JobInfoChip extends StatelessWidget {
  const _JobInfoChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyJobs extends StatelessWidget {
  const _EmptyJobs();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        'لا توجد وظائف مطابقة لهذه الفلاتر الآن.',
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textMuted,
          height: 1.5,
        ),
      ),
    );
  }
}
