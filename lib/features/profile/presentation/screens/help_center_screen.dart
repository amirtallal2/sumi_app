import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../store/presentation/screens/store_message_screen.dart';

abstract final class _HelpAssets {
  static const faqIllustration =
      'assets/images/profile/help_faq_illustration.png';
  static const aboutIllustration =
      'assets/images/profile/help_about_illustration.png';
  static const closeTicketIllustration =
      'assets/images/profile/support_close_illustration.png';
}

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({
    super.key,
    this.initialCategory = 'الكل',
    this.initialQuery = '',
    this.initialDraft,
    this.openComposerOnLoad = false,
  });

  final String initialCategory;
  final String initialQuery;
  final String? initialDraft;
  final bool openComposerOnLoad;

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  late List<Object> _tickets = List<Object>.of(_seedSupportTickets());

  List<_SupportTicketEntry> get _supportTickets {
    final migratedTickets = <_SupportTicketEntry>[];
    var needsMigration = false;

    for (var index = 0; index < _tickets.length; index += 1) {
      final entry = _tickets[index];
      if (entry is _SupportTicketEntry) {
        migratedTickets.add(entry);
        continue;
      }

      needsMigration = true;
      migratedTickets.add(_supportTicketFromLegacyEntry(entry, index));
    }

    if (needsMigration) {
      _tickets = List<Object>.of(migratedTickets);
    }

    return migratedTickets;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (widget.openComposerOnLoad) {
        _openSupportTickets(initialDraft: widget.initialDraft);
        return;
      }
      if (widget.initialQuery.trim().isNotEmpty) {
        _openPage(
          _HelpFaqScreen(
            initialCategory: widget.initialCategory,
            initialQuery: widget.initialQuery,
          ),
        );
      }
    });
  }

  void _openPage(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _openNamedRoute(String routeName) {
    Navigator.of(context).pushNamed(routeName);
  }

  void _openSupportTickets({String? initialDraft}) {
    _openPage(
      _SupportTicketsScreen(
        tickets: _supportTickets,
        initialDraft: initialDraft,
        onChanged: () {
          if (mounted) {
            setState(() {});
          }
        },
      ),
    );
  }

  void _openContact() {
    Navigator.of(context).pushNamed(
      AppRoutes.storeMessage,
      arguments: const StoreMessageArgs(
        initialMessage: 'مرحبًا، أحتاج مساعدة من مركز الدعم.',
      ),
    );
  }

  Future<void> _copyAppLink() async {
    await Clipboard.setData(
      const ClipboardData(text: 'https://sumi.app/invite'),
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط التطبيق')));
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _HelpHero(
                    onBack: () => Navigator.of(context).maybePop(),
                    onOpenTicket: _openSupportTickets,
                    onContact: _openContact,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, bottomPadding + 32),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _HelpMenuTile(
                        title: 'من نحن',
                        subtitle: 'تعرف علي قصة سومي',
                        icon: Icons.info_outline_rounded,
                        onTap: () => _openPage(const _HelpAboutScreen()),
                      ),
                      _HelpMenuTile(
                        title: 'خدمات سومي',
                        subtitle: 'خدمات إعلانية وتسويقية مختلفة',
                        icon: Icons.spa_outlined,
                        onTap: () => _openNamedRoute(AppRoutes.sumiServices),
                      ),
                      _HelpMenuTile(
                        title: 'التسويق بالعموله',
                        subtitle: 'أخبر صديقك واحصل على مكافأتك',
                        icon: Icons.campaign_outlined,
                        onTap: () => _openNamedRoute(AppRoutes.creatorShareWin),
                      ),
                      _HelpMenuTile(
                        title: 'انضم الينا',
                        subtitle: 'أخبر صديقك واحصل على مكافأتك',
                        icon: Icons.work_outline_rounded,
                        onTap: () => _openNamedRoute(AppRoutes.jobs),
                      ),
                      _HelpMenuTile(
                        title: 'وكلائنا',
                        subtitle: 'أخبر صديقك واحصل على مكافأتك',
                        icon: Icons.storefront_outlined,
                        onTap: () => _openNamedRoute(AppRoutes.merchantCenter),
                      ),
                      _HelpMenuTile(
                        title: 'الأسئلة الشائعة',
                        subtitle:
                            'تساعد على استكشاف الخدمات والإجابة على التساؤلات',
                        icon: Icons.help_outline_rounded,
                        onTap: () => _openPage(
                          _HelpFaqScreen(
                            initialCategory: widget.initialCategory,
                            initialQuery: widget.initialQuery,
                          ),
                        ),
                      ),
                      _HelpMenuTile(
                        title: 'سياسة الخصوصية',
                        subtitle: 'خصوصية المعلومات التي نجمعها وسبب جمعها',
                        icon: Icons.privacy_tip_outlined,
                        onTap: () => _openPage(
                          const _HelpArticleScreen(
                            title: 'سياسة الخصوصية',
                            sections: _privacySections,
                          ),
                        ),
                      ),
                      _HelpMenuTile(
                        title: 'الشروط والأحكام',
                        subtitle: 'حماية حقوق الأطراف وتوفير إطار قانوني',
                        icon: Icons.gavel_outlined,
                        onTap: () => _openPage(
                          const _HelpArticleScreen(
                            title: 'شروط الاستخدام',
                            sections: _termsSections,
                          ),
                        ),
                      ),
                      _HelpMenuTile(
                        title: 'مشاركة التطبيق',
                        subtitle: 'أخبر أصدقاءك وجمع مكافأتك',
                        icon: Icons.ios_share_rounded,
                        onTap: _copyAppLink,
                      ),
                    ]),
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

class _HelpHero extends StatelessWidget {
  const _HelpHero({
    required this.onBack,
    required this.onOpenTicket,
    required this.onContact,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenTicket;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 13, 24, 31),
      decoration: const BoxDecoration(color: Color(0xFF3E115A)),
      child: Column(
        children: [
          _HelpTopBar(title: 'مركز المساعده', dark: true, onBack: onBack),
          const SizedBox(height: 44),
          Text(
            'كيف يمكننا المساعدة؟',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'لم تجد الإجابة التي كنت تبحث عنها؟ اتصل بمركز الدعم لدينا!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontSize: 14,
              height: 1.65,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onContact,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF3E115A),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('تواصل معنا'),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: OutlinedButton(
                  onPressed: onOpenTicket,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE8D7F7)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('فتح تذكرة جديده'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HelpTopBar extends StatelessWidget {
  const _HelpTopBar({
    required this.title,
    required this.onBack,
    this.dark = false,
  });

  final String title;
  final VoidCallback onBack;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final titleColor = dark ? Colors.white : const Color(0xFF0C1836);
    final buttonColor = dark
        ? const Color(0xFF692C91)
        : const Color(0xFFF8F8F8);
    final iconColor = dark ? Colors.white : const Color(0xFF0C1836);

    return Row(
      children: [
        _HelpRoundButton(
          backgroundColor: buttonColor,
          iconColor: iconColor,
          onTap: onBack,
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: titleColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(width: 45),
      ],
    );
  }
}

class _HelpRoundButton extends StatelessWidget {
  const _HelpRoundButton({
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
    this.icon = Icons.arrow_forward_ios_rounded,
  });

  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 45,
          height: 45,
          child: Icon(icon, color: iconColor, size: 18),
        ),
      ),
    );
  }
}

class _HelpMenuTile extends StatelessWidget {
  const _HelpMenuTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.primaryDark, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF0C1836),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF9EA4AA),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.chevron_left_rounded,
              color: Color(0xFFB5BBC2),
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportTicketsScreen extends StatefulWidget {
  const _SupportTicketsScreen({
    required this.tickets,
    required this.onChanged,
    this.initialDraft,
  });

  final List<_SupportTicketEntry> tickets;
  final String? initialDraft;
  final VoidCallback onChanged;

  @override
  State<_SupportTicketsScreen> createState() => _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends State<_SupportTicketsScreen> {
  void _openTicket(_SupportTicketEntry ticket, {String? initialDraft}) {
    if (ticket.unreadCount != 0) {
      setState(() => ticket.unreadCount = 0);
      widget.onChanged();
    }

    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => _SupportTicketChatScreen(
              ticket: ticket,
              initialDraft: initialDraft,
              onChanged: () {
                if (mounted) {
                  setState(() {});
                }
                widget.onChanged();
              },
            ),
          ),
        )
        .then((_) {
          if (mounted) {
            setState(() {});
          }
          widget.onChanged();
        });
  }

  void _openNewTicket() {
    final nextId = 16250 + widget.tickets.length + 1;
    final ticket = _SupportTicketEntry(
      id: '$nextId',
      preview: widget.initialDraft?.trim().isNotEmpty == true
          ? widget.initialDraft!.trim()
          : 'تذكرة دعم جديدة',
      messages: [
        if (widget.initialDraft?.trim().isNotEmpty == true)
          _SupportMessage(text: widget.initialDraft!.trim(), fromUser: true),
      ],
    );
    setState(() => widget.tickets.insert(0, ticket));
    widget.onChanged();
    _openTicket(ticket, initialDraft: widget.initialDraft);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                  child: _HelpTopBar(
                    title: 'تذاكر الدعم الفني',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      4,
                      24,
                      MediaQuery.paddingOf(context).bottom + 34,
                    ),
                    children: [
                      Text(
                        'التذاكر تكون متاحة لمدة 24 ساعة بعد ذلك يتم اغلاقها ...',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.disabled,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          height: 2.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SupportNewTicketTile(onTap: _openNewTicket),
                      const SizedBox(height: 18),
                      ...widget.tickets.map(
                        (ticket) => _SupportTicketTile(
                          ticket: ticket,
                          onTap: () => _openTicket(ticket),
                        ),
                      ),
                    ],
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

class _SupportNewTicketTile extends StatelessWidget {
  const _SupportNewTicketTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            const _SupportAvatar(
              backgroundColor: AppColors.primary,
              icon: Icons.add_rounded,
              iconColor: AppColors.primarySurface,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'فتح تذكرة جديده',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportTicketTile extends StatelessWidget {
  const _SupportTicketTile({required this.ticket, required this.onTap});

  final _SupportTicketEntry ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SupportAvatar(
              backgroundColor: ticket.isClosed
                  ? const Color(0xFFFFEED9)
                  : const Color(0xFFF8F8F8),
              icon: Icons.person_outline_rounded,
              iconColor: ticket.isClosed
                  ? AppColors.accentOrange
                  : const Color(0xFF7991A4),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تذكرة رقم ${ticket.id}#',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ticket.preview,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: const Color(0xFF4A5E6D),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                height: 1.45,
                              ),
                        ),
                      ),
                      if (ticket.unreadCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 25,
                          height: 25,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF75555),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${ticket.unreadCount}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportTicketChatScreen extends StatefulWidget {
  const _SupportTicketChatScreen({
    required this.ticket,
    required this.onChanged,
    this.initialDraft,
  });

  final _SupportTicketEntry ticket;
  final String? initialDraft;
  final VoidCallback onChanged;

  @override
  State<_SupportTicketChatScreen> createState() =>
      _SupportTicketChatScreenState();
}

class _SupportTicketChatScreenState extends State<_SupportTicketChatScreen> {
  late final TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(
      text: widget.ticket.messages.isEmpty ? widget.initialDraft ?? '' : '',
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty || widget.ticket.isClosed) {
      return;
    }
    setState(() {
      widget.ticket.messages.add(_SupportMessage(text: text, fromUser: true));
      widget.ticket.preview = text;
      _messageController.clear();
    });
    widget.onChanged();
  }

  Future<void> _showCloseSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _CloseSupportTicketSheet(
          onStay: () => Navigator.of(sheetContext).pop(),
          onClose: () {
            Navigator.of(sheetContext).pop();
            setState(() {
              widget.ticket.isClosed = true;
              widget.ticket.preview = 'تم إغلاق تذكرة الدعم';
            });
            widget.onChanged();
            Navigator.of(context).maybePop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.ticket.messages;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                  child: _SupportChatTopBar(
                    title: 'تذكرة رقم ${widget.ticket.id}#',
                    onClose: _showCloseSheet,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.disabled,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        height: 2.2,
                      ),
                      children: const [
                        TextSpan(
                          text: 'اليوم 2025/1/22 الساعة 04:11     الدعم الفني ',
                        ),
                        TextSpan(
                          text: 'متاح الان',
                          style: TextStyle(color: Color(0xFF1ED29C)),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 70, 24, 28),
                    itemBuilder: (context, index) =>
                        _SupportMessageBubble(message: messages[index]),
                    separatorBuilder: (_, _) => const SizedBox(height: 34),
                    itemCount: messages.length,
                  ),
                ),
                _SupportChatInput(
                  controller: _messageController,
                  enabled: !widget.ticket.isClosed,
                  onSend: _sendMessage,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SupportChatTopBar extends StatelessWidget {
  const _SupportChatTopBar({required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _HelpRoundButton(
          backgroundColor: Colors.white,
          iconColor: AppColors.textSoft,
          icon: Icons.close_rounded,
          onTap: onClose,
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.title,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(width: 45),
      ],
    );
  }
}

class _SupportMessageBubble extends StatelessWidget {
  const _SupportMessageBubble({required this.message});

  final _SupportMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.fromUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 253),
          child: Container(
            padding: const EdgeInsets.fromLTRB(15, 12, 10, 14),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              message.text,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const _SupportAvatar(
            backgroundColor: Color(0xFFF8F8F8),
            icon: Icons.person_outline_rounded,
            iconColor: Color(0xFF7991A4),
            showOnlineIndicator: true,
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(17, 16, 17, 17),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  message.text,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF2B2F4E),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportChatInput extends StatelessWidget {
  const _SupportChatInput({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.paddingOf(context).bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D323D70),
            offset: Offset(0, -4),
            blurRadius: 31.7,
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFAFA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    decoration: const InputDecoration(
                      hintText: 'اكتب رسالتك هنا..',
                      hintTextDirection: TextDirection.rtl,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 18),
            Material(
              color: enabled ? AppColors.primary : AppColors.placeholder,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: enabled ? onSend : null,
                child: const SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CloseSupportTicketSheet extends StatelessWidget {
  const _CloseSupportTicketSheet({required this.onStay, required this.onClose});

  final VoidCallback onStay;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 15, 24, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFFDFE2EB),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: onStay,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.placeholder,
                  ),
                ),
              ),
              Container(
                width: 137,
                height: 138,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEED9),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  _HelpAssets.closeTicketIllustration,
                  width: 119,
                  height: 119,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'متاكد من اغلاق تذكرة الدعم!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF2B2F4E),
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'يتم اغلاق التذكرة بشكل نهائي بعد مساعدتك للحفاظ على سرية البيانات ..',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 40),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onStay,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 60),
                          side: const BorderSide(color: AppColors.textSoft),
                          foregroundColor: AppColors.textSoft,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('البقاء'),
                      ),
                    ),
                    const SizedBox(width: 22),
                    Expanded(
                      child: FilledButton(
                        onPressed: onClose,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 60),
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('اغلاق'),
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

class _SupportAvatar extends StatelessWidget {
  const _SupportAvatar({
    required this.backgroundColor,
    required this.icon,
    required this.iconColor,
    this.showOnlineIndicator = false,
  });

  final Color backgroundColor;
  final IconData icon;
  final Color iconColor;
  final bool showOnlineIndicator;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          if (showOnlineIndicator)
            Positioned(
              left: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF1ED29C),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HelpArticleScreen extends StatelessWidget {
  const _HelpArticleScreen({required this.title, required this.sections});

  final String title;
  final List<_HelpArticleSection> sections;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                  child: _HelpTopBar(
                    title: title,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      34,
                      24,
                      MediaQuery.paddingOf(context).bottom + 34,
                    ),
                    itemBuilder: (context, index) {
                      final section = sections[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.title,
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: const Color(0xFF0C1836),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            section.body,
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: const Color(0xFF0C1836),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w400,
                                  height: 1.55,
                                ),
                          ),
                        ],
                      );
                    },
                    separatorBuilder: (_, _) => const SizedBox(height: 28),
                    itemCount: sections.length,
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

class _HelpFaqScreen extends StatefulWidget {
  const _HelpFaqScreen({this.initialCategory = 'عام', this.initialQuery = ''});

  final String initialCategory;
  final String initialQuery;

  @override
  State<_HelpFaqScreen> createState() => _HelpFaqScreenState();
}

class _HelpFaqScreenState extends State<_HelpFaqScreen> {
  late final TextEditingController _searchController;
  late String _selectedCategory;
  int _expandedIndex = 1;

  @override
  void initState() {
    super.initState();
    _selectedCategory = _normalizeSupportCategory(widget.initialCategory);
    _searchController = TextEditingController(text: widget.initialQuery)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_HelpFaqEntry> get _filteredFaqs {
    final query = _searchController.text.trim();
    return _faqEntries
        .where((faq) {
          final matchesCategory = faq.category == _selectedCategory;
          final matchesQuery =
              query.isEmpty ||
              faq.question.contains(query) ||
              faq.answer.contains(query);
          return matchesCategory && matchesQuery;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final faqs = _filteredFaqs;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                  child: _HelpTopBar(
                    title: 'الاسئلة الشائعة',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      24,
                      24,
                      MediaQuery.paddingOf(context).bottom + 34,
                    ),
                    children: [
                      Center(
                        child: Image.asset(
                          _HelpAssets.faqIllustration,
                          width: 161,
                          height: 161,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        controller: _searchController,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        decoration: InputDecoration(
                          hintText: 'ابحث عن سؤالك',
                          hintTextDirection: TextDirection.rtl,
                          suffixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFFB5BBC2),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8F8F8),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: ['عام', 'الخدمات', 'المتجر']
                            .map(
                              (category) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: _FaqFilterButton(
                                    label: category,
                                    selected: _selectedCategory == category,
                                    onTap: () {
                                      setState(() {
                                        _selectedCategory = category;
                                        _expandedIndex = category == 'عام'
                                            ? 1
                                            : 0;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            )
                            .toList(growable: false),
                      ),
                      const SizedBox(height: 20),
                      if (faqs.isEmpty)
                        _HelpEmptyState(
                          title: 'لا توجد نتائج',
                          subtitle: 'جرّب كلمة بحث مختلفة أو تواصل مع الدعم.',
                        )
                      else
                        ...faqs.asMap().entries.map((entry) {
                          final index = entry.key;
                          final faq = entry.value;
                          return _FaqQuestionTile(
                            faq: faq,
                            expanded: index == _expandedIndex,
                            onTap: () {
                              setState(() {
                                _expandedIndex = _expandedIndex == index
                                    ? -1
                                    : index;
                              });
                            },
                          );
                        }),
                    ],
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

class _FaqFilterButton extends StatelessWidget {
  const _FaqFilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF3E115A) : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: selected ? Colors.white : const Color(0xFF8A929A),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _FaqQuestionTile extends StatelessWidget {
  const _FaqQuestionTile({
    required this.faq,
    required this.expanded,
    required this.onTap,
  });

  final _HelpFaqEntry faq;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEDEDED))),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      faq.question,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF0C1836),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Icon(
                    expanded
                        ? Icons.remove_circle_outline_rounded
                        : Icons.add_circle_outline_rounded,
                    color: const Color(0xFF9EA4AA),
                    size: 22,
                  ),
                ],
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 12, left: 12),
                  child: Text(
                    faq.answer,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF808890),
                      fontSize: 14,
                      height: 1.7,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                crossFadeState: expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 180),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpAboutScreen extends StatelessWidget {
  const _HelpAboutScreen();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                  child: _HelpTopBar(
                    title: 'من نحن',
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      34,
                      24,
                      MediaQuery.paddingOf(context).bottom + 34,
                    ),
                    children: [
                      Center(
                        child: Image.asset(
                          _HelpAssets.aboutIllustration,
                          width: 199,
                          height: 85,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Text(
                        'من نحن',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF0C1836),
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'سومي',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF0C1836),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _aboutBody,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF0C1836),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          height: 1.75,
                        ),
                      ),
                      const SizedBox(height: 28),
                      _AboutInfoBlock(
                        title: 'الشركة',
                        body: 'مؤسسة نطاق العلامة للخدمات التسويقية',
                      ),
                      const SizedBox(height: 18),
                      _AboutInfoBlock(
                        title: 'خدمة العملاء :',
                        body: '0570151550',
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'التواصل الإجتماعي :',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF0C1836),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Row(
                        children: [
                          _SocialCircle(icon: Icons.camera_alt_outlined),
                          SizedBox(width: 12),
                          _SocialCircle(icon: Icons.music_note_rounded),
                          SizedBox(width: 12),
                          _SocialCircle(icon: Icons.chat_bubble_outline),
                        ],
                      ),
                    ],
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

class _AboutInfoBlock extends StatelessWidget {
  const _AboutInfoBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: const Color(0xFF0C1836),
            fontSize: 18,
            fontWeight: FontWeight.w800,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF0C1836),
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}

class _SocialCircle extends StatelessWidget {
  const _SocialCircle({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: Color(0xFFF8F8F8),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: const Color(0xFF3E115A), size: 22),
    );
  }
}

class _HelpEmptyState extends StatelessWidget {
  const _HelpEmptyState({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF0C1836),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF637D92),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpArticleSection {
  const _HelpArticleSection({required this.title, required this.body});

  final String title;
  final String body;
}

class _HelpFaqEntry {
  const _HelpFaqEntry({
    required this.question,
    required this.answer,
    required this.category,
  });

  final String question;
  final String answer;
  final String category;
}

class _SupportTicketEntry {
  _SupportTicketEntry({
    required this.id,
    required this.preview,
    this.unreadCount = 0,
    this.isClosed = false,
    List<_SupportMessage>? messages,
  }) : messages = messages ?? List<_SupportMessage>.of(_defaultSupportMessages);

  final String id;
  String preview;
  int unreadCount;
  bool isClosed;
  final List<_SupportMessage> messages;
}

class _SupportMessage {
  const _SupportMessage({required this.text, required this.fromUser});

  final String text;
  final bool fromUser;
}

String _normalizeSupportCategory(String category) {
  if (category == 'المتجر' || category == 'الخدمات' || category == 'عام') {
    return category;
  }
  if (category == 'الدفع' || category == 'الطلبات') {
    return 'المتجر';
  }
  if (category == 'الحجز') {
    return 'الخدمات';
  }
  return 'عام';
}

List<_SupportTicketEntry> _seedSupportTickets() {
  return [
    _SupportTicketEntry(
      id: '16251',
      preview:
          'مرحبا احتاج الى مساعدتكم فى الغاء حجز الحدث القادم بسبب بعض الظروف هل يمكنكم مساعدتي!',
      unreadCount: 2,
    ),
    _SupportTicketEntry(
      id: '16250',
      preview:
          'مرحبا احتاج الى مساعدتكم فى الغاء حجز الحدث القادم بسبب بعض الظروف هل يمكنكم مساعدتي!',
    ),
  ];
}

_SupportTicketEntry _supportTicketFromLegacyEntry(Object entry, int index) {
  switch (entry) {
    case (
      category: final String category,
      message: final String message,
      status: final String status,
    ):
      return _SupportTicketEntry(
        id: '${16251 - index}',
        preview: message,
        isClosed: status.contains('مغلق'),
        messages: [
          _SupportMessage(text: message, fromUser: true),
          _SupportMessage(
            text: 'تم استلام طلبك بخصوص قسم $category وسنساعدك قريبًا.',
            fromUser: false,
          ),
        ],
      );
    default:
      return _SupportTicketEntry(
        id: '${16251 - index}',
        preview: 'تذكرة دعم فني',
        messages: const [],
      );
  }
}

const _defaultSupportMessages = <_SupportMessage>[
  _SupportMessage(
    text: 'مرحبا اشكرك انا فى انتظارك فى موعد الحجز',
    fromUser: true,
  ),
  _SupportMessage(
    text: 'مرحبا اشكرك انا فى انتظارك فى موعد الحجز',
    fromUser: true,
  ),
  _SupportMessage(text: 'يبدو وكأنه نص منسوخ، غير منظم', fromUser: false),
  _SupportMessage(
    text:
        'يمكن أن يتم تركيبه على أي تصميم دون مشكلة فلن يبدو وكأنه نص منسوخ، غير منظم، غير منسق',
    fromUser: false,
  ),
];

const _placeholderArticleBody =
    'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة. لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى إضافة إلى زيادة عدد الحروف التي يولدها التطبيق.';

const _termsSections = <_HelpArticleSection>[
  _HelpArticleSection(title: '1. قبول الشروط:', body: _placeholderArticleBody),
  _HelpArticleSection(
    title: '2. مسؤوليات المستخدم:',
    body: _placeholderArticleBody,
  ),
  _HelpArticleSection(
    title: '3. إدارة الفاتورة:',
    body: _placeholderArticleBody,
  ),
  _HelpArticleSection(title: '4. إنهاء الحجز :', body: _placeholderArticleBody),
  _HelpArticleSection(
    title: '5. حدود المسؤولية:',
    body: _placeholderArticleBody,
  ),
  _HelpArticleSection(
    title: '6. القانون الحاكم:',
    body: _placeholderArticleBody,
  ),
];

const _privacySections = <_HelpArticleSection>[
  _HelpArticleSection(
    title: '1. المعلومات التي نجمعها:',
    body: _placeholderArticleBody,
  ),
  _HelpArticleSection(
    title: '2. كيف نستخدم معلوماتك:',
    body: _placeholderArticleBody,
  ),
  _HelpArticleSection(title: '3. أمن البيانات:', body: _placeholderArticleBody),
  _HelpArticleSection(
    title: '4. خدمات الطرف الثالث:',
    body: _placeholderArticleBody,
  ),
  _HelpArticleSection(
    title: '5. اختيارات المستخدم:',
    body: _placeholderArticleBody,
  ),
  _HelpArticleSection(
    title: '6. اختيارات المستخدم:',
    body: _placeholderArticleBody,
  ),
];

const _faqEntries = <_HelpFaqEntry>[
  _HelpFaqEntry(
    question: 'ما هو هذا التطبيق التطبيق ؟',
    answer:
        'سومي منصة تجمع الخدمات والمتجر والمحتوى النسائي في تجربة واحدة، وتساعدك على الوصول للخدمات والمنتجات والعروض بسهولة.',
    category: 'عام',
  ),
  _HelpFaqEntry(
    question: 'كيف يمكنني الاستفاده من التطبيق؟',
    answer:
        'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة. لقد تم توليد هذا النص من مولد النص العربى، حيث يمكنك أن تولد مثل هذا النص أو العديد من النصوص الأخرى إضافة إلى زيادة عدد الحروف التي يولدها التطبيق.',
    category: 'عام',
  ),
  _HelpFaqEntry(
    question: 'كيف يتم التعامل مع بياناتي ؟',
    answer:
        'نتعامل مع بياناتك وفق سياسة الخصوصية داخل التطبيق، ونستخدمها لتحسين تجربتك وإدارة الطلبات والحجوزات وخدمات الدعم.',
    category: 'عام',
  ),
  _HelpFaqEntry(
    question: 'ازاي ممكن اغير بياناتي فى التطبيق ؟',
    answer:
        'يمكنك تعديل بياناتك من صفحة الملف الشخصي ثم شاشة تعديل الملف الشخصي، وسيتم حفظ التحديثات داخل حسابك.',
    category: 'عام',
  ),
  _HelpFaqEntry(
    question: 'هل يضاف مصاريف اضافيه عند الحجز ؟',
    answer:
        'أي رسوم إضافية تظهر قبل تأكيد الحجز أو الطلب داخل ملخص الدفع، حتى تكون التكلفة واضحة قبل الإتمام.',
    category: 'الخدمات',
  ),
  _HelpFaqEntry(
    question: 'عند الغاء الحجز هل يرجع فى حسابي كامل المبلغ المدفوع؟',
    answer:
        'يعتمد الاسترداد على حالة الحجز وسياسة الخدمة. عند قبول الإلغاء يظهر المبلغ في المحفظة أو وسيلة الدفع المتاحة.',
    category: 'الخدمات',
  ),
  _HelpFaqEntry(
    question: 'كيف أستخدم كود الخصم داخل السلة؟',
    answer:
        'من داخل شاشة السلة أضف الكود في حقل كوبون الخصم ثم اضغط تطبيق. إذا كان الكود صالحًا سيظهر الخصم مباشرة في ملخص الطلب.',
    category: 'المتجر',
  ),
  _HelpFaqEntry(
    question: 'كيف أسترجع مبلغ الطلب إلى المحفظة؟',
    answer:
        'أي طلب مسترد أو ملغي يمكن أن يعود إلى محفظتك مباشرة، وسيظهر كتاريخ حركة جديد داخل شاشة المحفظة.',
    category: 'المتجر',
  ),
];

const _aboutBody =
    'فكرة، شغف ثم هدف. هذا ما قد نصف به منصة سومي، فمنذ اللحظة الأولى لتأسيس سومي كانت الفكرة هي أن تكون بوابة لأكبر تجمع عصري للخدمات النسائية المميزة، بدأ الشغف في تنفيذ الفكرة فكان الهدف سومي.\n\n'
    'اسم "Somi" يأتي من أصل أفريقي وله عدة معاني في اللغة السواحيلية والزولوية والتشيوا. ومن بين تلك المعاني: العطر الجميل، البساطة والأصالة، الأمل والتفاؤل، والملكية والنبل. يعد "Somi" أيضًا اسمًا شخصيًا بشائر وجميل يعبر عن روح المرح والحيوية.';
