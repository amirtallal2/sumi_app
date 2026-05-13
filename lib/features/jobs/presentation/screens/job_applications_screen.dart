import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/jobs_data.dart';

class JobApplicationsScreen extends StatelessWidget {
  const JobApplicationsScreen({super.key});

  void _openChat(BuildContext context, JobApplicationEntry entry) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.jobApplicationChat, arguments: entry);
  }

  void _openJob(BuildContext context, JobApplicationEntry entry) {
    Navigator.of(context).pushNamed(AppRoutes.jobDetails, arguments: entry.job);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _JobsFlowHeader(
                title: 'سجل التقدم للوظائف',
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 34),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Text(
                        'عرض حالة كل فرصة مع توضيح سبب القبول أو الرفض',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.disabled,
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                          height: 1.5,
                        ),
                      );
                    }

                    final entry = jobApplicationEntries[index - 1];
                    return _ApplicationStatusCard(
                      entry: entry,
                      onOpenJob: () => _openJob(context, entry),
                      onOpenChat: () => _openChat(context, entry),
                    );
                  },
                  separatorBuilder: (_, index) =>
                      SizedBox(height: index == 0 ? 16 : 18),
                  itemCount: jobApplicationEntries.length + 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class JobApplicationChatScreen extends StatefulWidget {
  const JobApplicationChatScreen({super.key, required this.entry});

  final JobApplicationEntry entry;

  @override
  State<JobApplicationChatScreen> createState() =>
      _JobApplicationChatScreenState();
}

class _JobApplicationChatScreenState extends State<JobApplicationChatScreen> {
  late final TextEditingController _messageController;
  late final List<JobApplicationChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _messages = List<JobApplicationChatMessage>.of(defaultJobApplicationChat);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      return;
    }
    setState(() {
      _messages.add(JobApplicationChatMessage(text: message, isMine: true));
      _messageController.clear();
    });
  }

  void _attachFile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('سيتم تفعيل رفع الملفات لاحقاً')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _JobsFlowHeader(
                title: 'سجل التقدم للوظائف',
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 14),
                child: Text(
                  'اليوم 2025/1/22 الساعة 04:11',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.disabled,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    return _ChatBubble(message: message);
                  },
                  separatorBuilder: (_, _) => const SizedBox(height: 18),
                  itemCount: _messages.length,
                ),
              ),
              _ChatInputBar(
                controller: _messageController,
                onAttach: _attachFile,
                onSend: _sendMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JobsFlowHeader extends StatelessWidget {
  const _JobsFlowHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PositionedDirectional(
            start: 24,
            top: 13,
            child: _CircleIconButton(
              icon: Icons.arrow_forward_rounded,
              onTap: onBack,
            ),
          ),
          Text(
            title,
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

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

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
          child: Icon(icon, color: const Color(0xFF323F49), size: 24),
        ),
      ),
    );
  }
}

class _ApplicationStatusCard extends StatelessWidget {
  const _ApplicationStatusCard({
    required this.entry,
    required this.onOpenJob,
    required this.onOpenChat,
  });

  final JobApplicationEntry entry;
  final VoidCallback onOpenJob;
  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final statusColor = entry.status.color;
    final chipColor = entry.status == JobApplicationStatus.pending
        ? const Color(0xFF1A6AB3)
        : AppColors.primary;

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.cardBackground)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onOpenJob,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              entry.job.title,
                              textAlign: TextAlign.right,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.title,
                                    fontWeight: FontWeight.w800,
                                    height: 1.55,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${entry.job.details}\n${entry.job.workMode}\n${entry.job.level}',
                              textAlign: TextAlign.right,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: const Color(0xFF7991A4),
                                    fontSize: 8,
                                    height: 1.75,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const _ApplicationPhotoPlaceholder(size: 72),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _StatusAlert(entry: entry),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                _ApplicationInfoChip(
                  label: entry.job.salary,
                  icon: Icons.verified_user_outlined,
                  color: chipColor,
                  width: 144,
                ),
                _ApplicationInfoChip(
                  label: entry.job.city,
                  icon: Icons.location_on_outlined,
                  color: chipColor,
                  width: 76,
                ),
                _ApplicationInfoChip(
                  label: entry.companyName ?? entry.job.salonName,
                  icon: Icons.apartment_rounded,
                  color: chipColor,
                  width: 132,
                ),
              ],
            ),
            if (entry.status == JobApplicationStatus.accepted) ...[
              const SizedBox(height: 14),
              _AcceptedActions(onOpenChat: onOpenChat),
            ],
            const SizedBox(height: 14),
            _ReasonBlock(entry: entry, color: statusColor),
          ],
        ),
      ),
    );
  }
}

class _ApplicationPhotoPlaceholder extends StatelessWidget {
  const _ApplicationPhotoPlaceholder({
    required this.size,
    this.circular = false,
  });

  final double size;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFDEDEDE),
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(12),
      ),
    );
  }
}

class _StatusAlert extends StatelessWidget {
  const _StatusAlert({required this.entry});

  final JobApplicationEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: entry.status.backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(entry.status.icon, color: entry.status.color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              entry.statusMessage,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: entry.status.color,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationInfoChip extends StatelessWidget {
  const _ApplicationInfoChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.width,
  });

  final String label;
  final IconData icon;
  final Color color;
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
        border: Border.all(color: AppColors.cardBackground),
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
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 8,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 12, color: color),
        ],
      ),
    );
  }
}

class _AcceptedActions extends StatelessWidget {
  const _AcceptedActions({required this.onOpenChat});

  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onOpenChat,
                icon: const Icon(Icons.forum_outlined, size: 18),
                label: const Text('تصفح الرسائل'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: onOpenChat,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('تواصل مع الشركة'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'يمكنك الاتصال بالشركة لإتمام باقي الإجراءات',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.disabled,
            fontWeight: FontWeight.w600,
            fontSize: 11,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ReasonBlock extends StatelessWidget {
  const _ReasonBlock({required this.entry, required this.color});

  final JobApplicationEntry entry;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          entry.reasonTitle,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 8),
        ...entry.reasonLines.map(
          (reason) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 7),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    reason,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF7991A4),
                      fontWeight: FontWeight.w600,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final JobApplicationChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isMine) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.66,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              message.text,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const _ApplicationPhotoPlaceholder(size: 40, circular: true),
        const SizedBox(width: 9),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white),
            ),
            child: Text(
              message.text,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF2B2F4E),
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  const _ChatInputBar({
    required this.controller,
    required this.onAttach,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D323D70),
            blurRadius: 31.7,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.right,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: 'اكتب رسالتك هنا..',
                    hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSoft,
                      fontWeight: FontWeight.w600,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 17),
                    prefixIcon: IconButton(
                      onPressed: onAttach,
                      icon: const Icon(
                        Icons.file_upload_outlined,
                        color: AppColors.textSoft,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onSend,
                child: const SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(Icons.send_rounded, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on JobApplicationStatus {
  Color get color {
    switch (this) {
      case JobApplicationStatus.accepted:
        return const Color(0xFF12D18E);
      case JobApplicationStatus.rejected:
        return const Color(0xFFF75555);
      case JobApplicationStatus.pending:
        return AppColors.accentOrange;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case JobApplicationStatus.accepted:
        return const Color(0x1412D18E);
      case JobApplicationStatus.rejected:
        return const Color(0x14F75555);
      case JobApplicationStatus.pending:
        return AppColors.warningBackground;
    }
  }

  IconData get icon {
    switch (this) {
      case JobApplicationStatus.accepted:
        return Icons.check_circle_rounded;
      case JobApplicationStatus.rejected:
        return Icons.cancel_rounded;
      case JobApplicationStatus.pending:
        return Icons.info_rounded;
    }
  }
}
