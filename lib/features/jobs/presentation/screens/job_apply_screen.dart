import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/jobs_data.dart';

enum _ApplyStage { details, cv }

enum _CvUploadState { empty, uploading, uploaded }

class JobApplyScreen extends StatefulWidget {
  const JobApplyScreen({super.key, required this.job});

  final JobListing job;

  @override
  State<JobApplyScreen> createState() => _JobApplyScreenState();
}

class _JobApplyScreenState extends State<JobApplyScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _specialtyController;
  late final TextEditingController _experienceController;
  late final TextEditingController _bioController;

  _ApplyStage _stage = _ApplyStage.details;
  _CvUploadState _cvState = _CvUploadState.empty;
  bool _showingSuccess = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _specialtyController = TextEditingController();
    _experienceController = TextEditingController();
    _bioController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _specialtyController.dispose();
    _experienceController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (_stage == _ApplyStage.cv) {
      setState(() => _stage = _ApplyStage.details);
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleNext() {
    if (_stage == _ApplyStage.details) {
      if (!(_formKey.currentState?.validate() ?? false)) {
        return;
      }
      setState(() => _stage = _ApplyStage.cv);
      return;
    }

    switch (_cvState) {
      case _CvUploadState.empty:
        _startCvUpload();
      case _CvUploadState.uploading:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('برجاء انتظار اكتمال رفع السيرة الذاتية'),
          ),
        );
      case _CvUploadState.uploaded:
        _showSuccessSheet();
    }
  }

  Future<void> _startCvUpload() async {
    if (_cvState == _CvUploadState.uploading) {
      return;
    }
    setState(() => _cvState = _CvUploadState.uploading);
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (!mounted || _cvState != _CvUploadState.uploading) {
      return;
    }
    setState(() => _cvState = _CvUploadState.uploaded);
  }

  void _removeCv() {
    if (_cvState == _CvUploadState.empty) {
      return;
    }
    setState(() => _cvState = _CvUploadState.empty);
  }

  Future<void> _showSuccessSheet() async {
    if (_showingSuccess) {
      return;
    }
    setState(() => _showingSuccess = true);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _ApplySuccessSheet(
          onOrders: () {
            Navigator.of(sheetContext).pop();
            Navigator.of(context).pushNamed(AppRoutes.jobApplications);
          },
          onBrowseJobs: () {
            Navigator.of(sheetContext).pop();
            Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.jobs,
              (route) => route.settings.name == AppRoutes.home || route.isFirst,
            );
          },
          onClose: () => Navigator.of(sheetContext).pop(),
        );
      },
    );

    if (mounted) {
      setState(() => _showingSuccess = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCvStage = _stage == _ApplyStage.cv;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: _ApplyBottomButton(
          enabled: !_showingSuccess,
          label: _cvState == _CvUploadState.uploading
              ? 'جارى الرفع...'
              : 'التالى',
          onPressed: _handleNext,
        ),
        body: SafeArea(
          bottom: false,
          child: Form(
            key: _formKey,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 13, 24, 26),
              children: [
                _ApplyFlowHeader(
                  progress: isCvStage ? 0.56 : 0.28,
                  onClose: _goBack,
                ),
                const SizedBox(height: 24),
                Text(
                  'التقدم للوظيفة',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 14),
                _ApplyJobSummary(job: widget.job),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: isCvStage
                      ? _CvUploadStep(
                          key: const ValueKey('cv-step'),
                          state: _cvState,
                          onUpload: _startCvUpload,
                          onRemove: _removeCv,
                        )
                      : _ApplicantDetailsStep(
                          key: const ValueKey('details-step'),
                          emailController: _emailController,
                          phoneController: _phoneController,
                          specialtyController: _specialtyController,
                          experienceController: _experienceController,
                          bioController: _bioController,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplyFlowHeader extends StatelessWidget {
  const _ApplyFlowHeader({required this.progress, required this.onClose});

  final double progress;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 11,
                value: progress,
                backgroundColor: const Color(0xFFF8F8F8),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF1ED29C),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Material(
            color: Colors.white,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.border),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onClose,
              child: const SizedBox(
                width: 55,
                height: 55,
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.textSoft,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicantDetailsStep extends StatelessWidget {
  const _ApplicantDetailsStep({
    super.key,
    required this.emailController,
    required this.phoneController,
    required this.specialtyController,
    required this.experienceController,
    required this.bioController,
  });

  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController specialtyController;
  final TextEditingController experienceController;
  final TextEditingController bioController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ApplyTextField(
          controller: emailController,
          label: 'البريد الإلكتروني',
          hint: 'example@email.com',
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            final text = value.trim();
            if (text.isEmpty) {
              return 'اكتب البريد الإلكتروني';
            }
            if (!text.contains('@')) {
              return 'اكتب بريد إلكتروني صحيح';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _ApplyTextField(
          controller: phoneController,
          label: 'رقم الجوال',
          hint: '05xxxxxxxx',
          keyboardType: TextInputType.phone,
          validator: (value) => value.trim().isEmpty ? 'اكتب رقم الجوال' : null,
        ),
        const SizedBox(height: 14),
        const _CountryField(),
        const SizedBox(height: 14),
        _ApplyTextField(
          controller: specialtyController,
          label: 'التخصص',
          hint: 'مثال: تجميل، خدمة عملاء، تصميم',
          validator: (value) => value.trim().isEmpty ? 'اكتب التخصص' : null,
        ),
        const SizedBox(height: 14),
        _ApplyTextField(
          controller: experienceController,
          label: 'سنوات الخبرة',
          hint: 'مثال: سنتين',
          validator: (value) =>
              value.trim().isEmpty ? 'اكتب سنوات الخبرة' : null,
        ),
        const SizedBox(height: 14),
        _ApplyTextField(
          controller: bioController,
          label: 'وصف عنك',
          hint: 'اكتب نبذة مختصرة عن خبرتك وسبب اهتمامك بالوظيفة',
          maxLines: 5,
          validator: (value) => value.trim().isEmpty ? 'اكتب وصف مختصر' : null,
        ),
      ],
    );
  }
}

class _CvUploadStep extends StatelessWidget {
  const _CvUploadStep({
    super.key,
    required this.state,
    required this.onUpload,
    required this.onRemove,
  });

  final _CvUploadState state;
  final VoidCallback onUpload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state != _CvUploadState.empty) ...[
          _CvProgressCard(state: state, onRemove: onRemove),
          const SizedBox(height: 14),
        ],
        _CvUploader(onTap: onUpload),
        const SizedBox(height: 15),
        Text.rich(
          TextSpan(
            children: const [
              TextSpan(
                text: 'بمجرد تسجيلك، إنت توافق على ',
                style: TextStyle(color: AppColors.textSoft),
              ),
              TextSpan(
                text: 'الشروط والأحكام',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _CvProgressCard extends StatelessWidget {
  const _CvProgressCard({required this.state, required this.onRemove});

  final _CvUploadState state;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isUploading = state == _CvUploadState.uploading;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.insert_drive_file_outlined,
            color: Color(0xFF374151),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: onRemove,
                      borderRadius: BorderRadius.circular(16),
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(
                          Icons.cancel_outlined,
                          color: Color(0xFF4B5563),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'CV Document.pdf',
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: const Color(0xFF111827),
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '300 KB',
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: const Color(0xFF4B5563),
                                  fontSize: 12,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isUploading) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      minHeight: 5,
                      value: 0.47,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF1ED29C),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CvUploader extends StatelessWidget {
  const _CvUploader({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySurface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 128,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          foregroundDecoration: ShapeDecoration(
            shape: _DashedRoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.primary,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.upload_file_rounded,
                color: AppColors.textSoft,
                size: 28,
              ),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(
                  children: const [
                    TextSpan(
                      text: 'قم برفع سيرتك الذاتية هنا',
                      style: TextStyle(color: AppColors.primary),
                    ),
                    TextSpan(
                      text: '. يفضل صيغة PDF',
                      style: TextStyle(color: Color(0xFF4B5563)),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRoundedRectangleBorder extends ShapeBorder {
  const _DashedRoundedRectangleBorder({
    required this.borderRadius,
    required this.color,
  });

  final BorderRadius borderRadius;
  final Color color;

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(1);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..addRRect(borderRadius.resolve(textDirection).toRRect(rect.deflate(1)));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(borderRadius.resolve(textDirection).toRRect(rect));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final rrect = borderRadius
        .resolve(textDirection)
        .toRRect(rect.deflate(0.5));
    final path = Path()..addRRect(rrect);
    final metric = path.computeMetrics().first;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    var distance = 0.0;
    const dash = 6.0;
    const gap = 4.0;
    while (distance < metric.length) {
      final next = distance + dash;
      canvas.drawPath(metric.extractPath(distance, next), paint);
      distance = next + gap;
    }
  }

  @override
  ShapeBorder scale(double t) {
    return _DashedRoundedRectangleBorder(
      borderRadius: borderRadius * t,
      color: color,
    );
  }
}

class _ApplyBottomButton extends StatelessWidget {
  const _ApplyBottomButton({
    required this.enabled,
    required this.label,
    required this.onPressed,
  });

  final bool enabled;
  final String label;
  final VoidCallback onPressed;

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
        child: FilledButton(
          onPressed: enabled ? onPressed : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class _ApplySuccessSheet extends StatelessWidget {
  const _ApplySuccessSheet({
    required this.onOrders,
    required this.onBrowseJobs,
    required this.onClose,
  });

  final VoidCallback onOrders;
  final VoidCallback onBrowseJobs;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  onPressed: onClose,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.placeholder,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF1ED29C),
                size: 138,
              ),
              const SizedBox(height: 20),
              Text(
                'تم التقديم على الوظيفة بنجاح',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF2B2F4E),
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'يمكنك تتبع حالة طلب الوظيفة في سجل التقدم',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 38),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onOrders,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 60),
                        foregroundColor: AppColors.textSoft,
                        side: const BorderSide(color: AppColors.textSoft),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('سجل التقدم'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: onBrowseJobs,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'تصفح الوظائف المتاحة',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplyJobSummary extends StatelessWidget {
  const _ApplyJobSummary({required this.job});

  final JobListing job;

  @override
  Widget build(BuildContext context) {
    final logo = job.logoPath ?? job.imagePath;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${job.details}\n${job.workMode}\n${job.level}',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF7991A4),
                      fontSize: 8,
                      height: 1.75,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 90,
              height: 90,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFDEDEDE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: logo == null
                  ? const Icon(Icons.work_outline_rounded)
                  : Image.asset(logo, fit: BoxFit.contain),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          children: [
            _ApplyInfoChip(
              label: job.salary,
              icon: Icons.verified_user_outlined,
              width: 144,
            ),
            _ApplyInfoChip(
              label: job.city,
              icon: Icons.location_on_outlined,
              width: 76,
            ),
            _ApplyInfoChip(
              label: job.salonName,
              icon: Icons.apartment_rounded,
              width: 120,
            ),
          ],
        ),
      ],
    );
  }
}

class _ApplyInfoChip extends StatelessWidget {
  const _ApplyInfoChip({
    required this.label,
    required this.icon,
    required this.width,
  });

  final String label;
  final IconData icon;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF8F8F8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 8,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 12, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _ApplyTextField extends StatelessWidget {
  const _ApplyTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.validator,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String value) validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          textAlign: TextAlign.right,
          decoration: _inputDecoration(context, hint),
          validator: (value) => validator(value ?? ''),
        ),
      ],
    );
  }
}

class _CountryField extends StatelessWidget {
  const _CountryField();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'السعودية',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.keyboard_arrow_down_rounded),
              const Spacer(),
              Text(
                'السعودية',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

InputDecoration _inputDecoration(BuildContext context, String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.textSoft, height: 1.4),
    filled: true,
    fillColor: const Color(0xFFF8F9FB),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.primary),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.accentRed),
    ),
  );
}
