import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../profile/presentation/data/profile_data.dart';

class CreatorShareWinScreen extends StatefulWidget {
  const CreatorShareWinScreen({
    super.key,
    this.sourceLabel,
    this.highlightPointsShortcut = false,
  });

  final String? sourceLabel;
  final bool highlightPointsShortcut;

  @override
  State<CreatorShareWinScreen> createState() => _CreatorShareWinScreenState();
}

class _CreatorShareWinScreenState extends State<CreatorShareWinScreen> {
  static const String _inviteCode = 'F5C993';
  static const String _inviteLink = 'https://sumi.app/invite/F5C993';

  int _currentBalance = 590;
  int _totalEarnings = 450;
  int _registeredUsers = 7;
  bool _giftClaimed = false;

  final List<_ShareHistoryEntry> _history = <_ShareHistoryEntry>[
    const _ShareHistoryEntry(
      title: 'استخدام فى حجز موعد مع خبير',
      amount: '466 نقطة تم استخدامها',
      date: 'يوم الاربعاء 15 مارس 2024 . الساعة 02:24',
      leadingTitle: 'سجل صديقك',
      friendName: 'محمود رمضان',
      codeLabel: 'من خلال الكود',
    ),
  ];

  Future<void> _copyInviteCode({bool openShareSheet = false}) async {
    await Clipboard.setData(const ClipboardData(text: _inviteCode));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ كود المشاركة')));
    if (openShareSheet) {
      await _showShareSheet();
    }
  }

  Future<void> _copyInviteLink() async {
    await Clipboard.setData(const ClipboardData(text: _inviteLink));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ رابط الدعوة')));
  }

  void _openWithdrawRequest() {
    Navigator.of(context).pushNamed(
      AppRoutes.wallet,
      arguments: const WalletScreenArgs(initialFilter: 'طلب سحب رصيد'),
    );
  }

  void _openWithdrawHistory() {
    Navigator.of(context).pushNamed(
      AppRoutes.wallet,
      arguments: const WalletScreenArgs(initialFilter: 'سجل السحب'),
    );
  }

  void _openBooking() {
    Navigator.of(context).pushNamed(AppRoutes.booking, arguments: 'الكل');
  }

  void _openPoints() {
    Navigator.of(context).pushNamed(AppRoutes.creatorPoints);
  }

  Future<void> _showShareSheet() async {
    final result = await showModalBottomSheet<_ShareSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _ShareCodeSheet(
        onCopyLink: () => Navigator.of(sheetContext).pop(
          const _ShareSheetResult(
            action: _ShareSheetAction.copyLink,
            label: 'نسخ الرابط',
          ),
        ),
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    switch (result.action) {
      case _ShareSheetAction.copyLink:
        await _copyInviteLink();
      case _ShareSheetAction.share:
        setState(() {
          _registeredUsers += 1;
          _history.insert(
            0,
            _ShareHistoryEntry(
              title: 'مشاركة الكود عبر ${result.label}',
              amount: 'بانتظار تسجيل صديقك',
              date: 'الآن',
              leadingTitle: 'تمت المشاركة',
              friendName: result.label,
              codeLabel: 'كود : $_inviteCode',
            ),
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تمت مشاركة الكود عبر ${result.label}')),
        );
    }
  }

  void _showWithdrawHistory() => _openWithdrawHistory();

  Future<void> _showGiftSheet({required bool useSecondGift}) async {
    final claimedAtOpen = _giftClaimed;
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x800F315C),
      builder: (sheetContext) => _GiftBottomSheet(
        alreadyClaimed: claimedAtOpen,
        giftAsset: useSecondGift
            ? _ShareWinAssets.giftVariantB
            : _ShareWinAssets.giftVariantA,
      ),
    );

    if (!mounted || action != 'claim') {
      return;
    }

    if (!claimedAtOpen) {
      setState(() {
        _giftClaimed = true;
        _currentBalance += 50;
        _totalEarnings += 50;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم استلام 50 نقطة هدية')));
      if (widget.highlightPointsShortcut) {
        _openPoints();
      }
      return;
    }

    _openPoints();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          bottomNavigationBar: _InviteCodeBar(
            code: _inviteCode,
            onCopyAndShare: () => _copyInviteCode(openShareSheet: true),
          ),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _ShareWinHeader(
                  onBack: () => Navigator.of(context).maybePop(),
                  onHistory: _showWithdrawHistory,
                ),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                    children: [
                      _ReferralLevels(),
                      const SizedBox(height: 20),
                      _IntroSection(sourceLabel: widget.sourceLabel),
                      const SizedBox(height: 18),
                      const _DashedDivider(),
                      const SizedBox(height: 18),
                      _ReferralStats(
                        currentBalance: _currentBalance,
                        totalEarnings: _totalEarnings,
                        registeredUsers: _registeredUsers,
                      ),
                      const SizedBox(height: 18),
                      const _DashedDivider(),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _PrimaryActionButton(
                              label: 'سحب الرصيد',
                              icon: Icons.account_balance_wallet_rounded,
                              onTap: _openWithdrawRequest,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SecondaryActionButton(
                              label: 'استخدام فى حجز',
                              icon: Icons.calendar_month_rounded,
                              onTap: _openBooking,
                            ),
                          ),
                        ],
                      ),
                      if (widget.highlightPointsShortcut) ...[
                        const SizedBox(height: 12),
                        _PointsShortcut(onTap: _openPoints),
                      ],
                      const SizedBox(height: 22),
                      Text(
                        'سجل السحب',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.title,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final entry in _history) ...[
                        _HistoryEntryCard(
                          entry: entry,
                          onTap: () => _showGiftSheet(useSecondGift: true),
                        ),
                        const SizedBox(height: 10),
                      ],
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

class _ShareWinHeader extends StatelessWidget {
  const _ShareWinHeader({required this.onBack, required this.onHistory});

  final VoidCallback onBack;
  final VoidCallback onHistory;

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
            child: _CircleBackButton(onTap: onBack),
          ),
          Center(
            child: Text(
              'شارك وإربح',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w900,
                height: 1.39,
              ),
            ),
          ),
          PositionedDirectional(
            end: 24,
            top: 20,
            child: _HistoryPill(onTap: onHistory),
          ),
        ],
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(
          width: 55,
          height: 55,
          child: Icon(
            Icons.arrow_forward_rounded,
            color: AppColors.title,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _HistoryPill extends StatelessWidget {
  const _HistoryPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySurface,
      borderRadius: BorderRadius.circular(27),
      child: InkWell(
        borderRadius: BorderRadius.circular(27),
        onTap: onTap,
        child: SizedBox(
          width: 108,
          height: 40,
          child: Center(
            child: Text(
              'سجل السحب',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReferralLevels extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tiers = <_ReferralTierData>[
      const _ReferralTierData(
        title: 'الذهبية',
        subtitle: '07% عائد على كل تسجيل من خلالك',
        asset: _ShareWinAssets.tierSilver,
        titleColor: AppColors.title,
      ),
      const _ReferralTierData(
        title: 'الفضية',
        subtitle: '04% عائد على كل تسجيل من خلالك',
        asset: _ShareWinAssets.tierSilver,
        titleColor: AppColors.title,
      ),
      const _ReferralTierData(
        title: 'البرونزية',
        subtitle: '03% عائد على كل تسجيل من خلالك',
        asset: _ShareWinAssets.tierGold,
        titleColor: Color(0xFFF68801),
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 75,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PositionedDirectional(
                start: 67,
                end: 75,
                top: 46,
                child: Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Expanded(
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F8F8),
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    Container(
                      width: 56,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF9500), Color(0xFFFEC93B)],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F8F8),
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                textDirection: TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final tier in tiers)
                    SizedBox(
                      width: 86,
                      child: Image.asset(
                        tier.asset,
                        width: 75,
                        height: 75,
                        fit: BoxFit.contain,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Row(
          textDirection: TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [for (final tier in tiers) _ReferralTier(data: tier)],
        ),
      ],
    );
  }
}

class _ReferralTier extends StatelessWidget {
  const _ReferralTier({required this.data});

  final _ReferralTierData data;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      child: Column(
        children: [
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: data.titleColor,
              fontWeight: FontWeight.w800,
              height: 1.39,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.subtitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: const Color(0xFFA1B2BF),
              fontSize: 8,
              fontWeight: FontWeight.w600,
              height: 1.39,
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroSection extends StatelessWidget {
  const _IntroSection({required this.sourceLabel});

  final String? sourceLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'مرحبا بك فى نظام الاحالة',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'اكسب نقاط مكافآت مع كل حجز أو مشاركة للتطبيق مع صديقاتك، واستخدمي النقاط للحصول على خصومات حصرية على خدمات الجمال والموضة. اجمعي النقاط بسهولة واستمتعي بأفضل العروض المصممة لكِ!',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: const Color(0xFF7991A4),
            fontWeight: FontWeight.w500,
            height: 1.45,
          ),
        ),
        if (sourceLabel != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'تم الدخول من $sourceLabel',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedLinePainter(),
      size: const Size.fromHeight(2),
    );
  }
}

class _ReferralStats extends StatelessWidget {
  const _ReferralStats({
    required this.currentBalance,
    required this.totalEarnings,
    required this.registeredUsers,
  });

  final int currentBalance;
  final int totalEarnings;
  final int registeredUsers;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _BalanceRow(
          title: 'رصيد حسابك الحالى :',
          value: '$currentBalance ريال سعودي',
        ),
        const SizedBox(height: 14),
        _BalanceRow(
          title: 'اجمالى أرباحك :',
          value: '$totalEarnings ريال سعودي',
        ),
        const SizedBox(height: 14),
        _BalanceRow(
          title: 'عدد من سجل من خلالك :',
          value: '$registeredUsers مستخدمين',
        ),
      ],
    );
  }
}

class _BalanceRow extends StatelessWidget {
  const _BalanceRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF7991A4),
            fontWeight: FontWeight.w600,
            height: 1.39,
          ),
        ),
        const Spacer(),
        Text(
          value,
          textAlign: TextAlign.left,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            height: 1.39,
          ),
        ),
      ],
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  const _SecondaryActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _PointsShortcut extends StatelessWidget {
  const _PointsShortcut({required this.onTap});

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
              const Icon(Icons.card_giftcard_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'عرض نقاط المكافآت',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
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

class _HistoryEntryCard extends StatelessWidget {
  const _HistoryEntryCard({required this.entry, required this.onTap});

  final _ShareHistoryEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Image.asset(_ShareWinAssets.coinIcon),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.amount,
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                entry.date,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HistoryTag(entry.leadingTitle),
                  _HistoryTag(entry.friendName, isStrong: true),
                  _HistoryTag(entry.codeLabel),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryTag extends StatelessWidget {
  const _HistoryTag(this.label, {this.isStrong = false});

  final String label;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isStrong ? AppColors.primarySurface : const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: isStrong ? AppColors.primary : AppColors.textMuted,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InviteCodeBar extends StatelessWidget {
  const _InviteCodeBar({required this.code, required this.onCopyAndShare});

  final String code;
  final VoidCallback onCopyAndShare;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          24,
          18,
          24,
          18 + MediaQuery.paddingOf(context).bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x0D04060F),
              blurRadius: 60,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'كود : $code',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w900,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: onCopyAndShare,
              icon: const Icon(Icons.sticky_note_2_rounded, size: 22),
              label: const Text('نسخ كود المشاركة'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(60),
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareCodeSheet extends StatelessWidget {
  const _ShareCodeSheet({required this.onCopyLink});

  final VoidCallback onCopyLink;

  static const _friends = <_ShareTarget>[
    _ShareTarget(
      label: 'صابر النجار',
      asset: _ShareWinAssets.friendSaber,
      badgeAsset: _ShareWinAssets.badgeWhatsApp,
    ),
    _ShareTarget(
      label: 'محمود عبدالله',
      asset: _ShareWinAssets.friendMahmoud,
      badgeAsset: _ShareWinAssets.badgeWhatsApp,
    ),
    _ShareTarget(
      label: 'عمر الكيلانى',
      asset: _ShareWinAssets.friendOmar,
      badgeAsset: _ShareWinAssets.badgeTelegram,
    ),
    _ShareTarget(
      label: 'يوسف خميس',
      asset: _ShareWinAssets.friendYoussef,
      badgeAsset: _ShareWinAssets.badgeFacebook,
    ),
    _ShareTarget(
      label: 'سيف سليم',
      asset: _ShareWinAssets.friendSaif,
      badgeAsset: _ShareWinAssets.badgeWhatsApp,
    ),
  ];

  static const _socials = <_ShareTarget>[
    _ShareTarget(label: 'WeChat', icon: Icons.wechat_rounded),
    _ShareTarget(label: 'Chat', icon: Icons.chat_bubble_rounded),
    _ShareTarget(label: 'Yahoo', icon: Icons.alternate_email_rounded),
    _ShareTarget(label: 'Twitter', icon: Icons.close_rounded),
    _ShareTarget(label: 'واتساب', asset: _ShareWinAssets.socialWhatsApp),
    _ShareTarget(label: 'تلجرام', asset: _ShareWinAssets.socialTelegram),
    _ShareTarget(label: 'انستقرام', asset: _ShareWinAssets.socialInstagram),
    _ShareTarget(label: 'فيسبوك', asset: _ShareWinAssets.socialFacebook),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border.all(color: AppColors.softBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _SheetHandle(width: 38, height: 3),
              const SizedBox(height: 22),
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.title,
                  ),
                  Expanded(
                    child: Text(
                      'مشاركة الكود',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w800,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 22),
              const _SheetDividerLabel('الاصدقاء'),
              const SizedBox(height: 14),
              _ShareTargetsRow(targets: _friends),
              const SizedBox(height: 24),
              const _SheetDividerLabel('وسائل التواصل الاجتماعي'),
              const SizedBox(height: 14),
              _ShareTargetsRow(targets: _socials),
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: InkWell(
                  onTap: onCopyLink,
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 79,
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.copy_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'نسخ الرابط',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareTargetsRow extends StatelessWidget {
  const _ShareTargetsRow({required this.targets});

  final List<_ShareTarget> targets;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          for (final target in targets) ...[
            _ShareTargetTile(target: target),
            const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}

class _ShareTargetTile extends StatelessWidget {
  const _ShareTargetTile({required this.target});

  final _ShareTarget target;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(
        _ShareSheetResult(action: _ShareSheetAction.share, label: target.label),
      ),
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 80,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _ShareAvatar(target: target),
                if (target.badgeAsset != null)
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    child: Image.asset(
                      target.badgeAsset!,
                      width: 17,
                      height: 17,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              target.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareAvatar extends StatelessWidget {
  const _ShareAvatar({required this.target});

  final _ShareTarget target;

  @override
  Widget build(BuildContext context) {
    if (target.asset != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(
          target.badgeAsset == null ? 14 : 68,
        ),
        child: Container(
          width: target.badgeAsset == null ? 60 : 68,
          height: target.badgeAsset == null ? 60 : 68,
          color: AppColors.primarySurface,
          child: Image.asset(target.asset!, fit: BoxFit.cover),
        ),
      );
    }

    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        target.icon ?? Icons.share_rounded,
        color: AppColors.primary,
        size: 28,
      ),
    );
  }
}

class _GiftBottomSheet extends StatelessWidget {
  const _GiftBottomSheet({
    required this.alreadyClaimed,
    required this.giftAsset,
  });

  final bool alreadyClaimed;
  final String giftAsset;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 36),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SheetHandle(width: 60, height: 6),
              const SizedBox(height: 7),
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: Text(
                      'هدية',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Image.asset(giftAsset, width: 143, height: 143),
              const SizedBox(height: 20),
              Text(
                alreadyClaimed ? 'تم استلام الهدية' : 'كسبت 50 نقطة هدية!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.title,
                  fontWeight: FontWeight.w900,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                alreadyClaimed
                    ? 'تمت إضافة الهدية إلى نقاط المكافآت لديك سابقًا.'
                    : 'حصلت على 50 نقطة في نقاط المكافآت لديك مقابل تسجيل صديقك من خلال رمز الدعوه الخاص بيك',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 30),
              FilledButton(
                onPressed: () => Navigator.of(context).pop('claim'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(60),
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  alreadyClaimed ? 'عرض نقاطي' : 'استلام الهدية',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetDividerLabel extends StatelessWidget {
  const _SheetDividerLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.softBorder, height: 1)),
        const SizedBox(width: 16),
        Text(
          label,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: const Color(0xFFB6C3CD),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.softBorder
      ..strokeWidth = 1;
    const dashWidth = 8.0;
    const dashGap = 5.0;
    var startX = 0.0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ReferralTierData {
  const _ReferralTierData({
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.titleColor,
  });

  final String title;
  final String subtitle;
  final String asset;
  final Color titleColor;
}

class _ShareHistoryEntry {
  const _ShareHistoryEntry({
    required this.title,
    required this.amount,
    required this.date,
    required this.leadingTitle,
    required this.friendName,
    required this.codeLabel,
  });

  final String title;
  final String amount;
  final String date;
  final String leadingTitle;
  final String friendName;
  final String codeLabel;
}

class _ShareTarget {
  const _ShareTarget({
    required this.label,
    this.asset,
    this.badgeAsset,
    this.icon,
  });

  final String label;
  final String? asset;
  final String? badgeAsset;
  final IconData? icon;
}

class _ShareSheetResult {
  const _ShareSheetResult({required this.action, required this.label});

  final _ShareSheetAction action;
  final String label;
}

enum _ShareSheetAction { copyLink, share }

abstract final class _ShareWinAssets {
  static const tierSilver =
      'assets/images/creator_center/share_tier_silver.png';
  static const tierGold = 'assets/images/creator_center/share_tier_gold.png';
  static const coinIcon = 'assets/images/creator_center/share_coin_icon.png';
  static const friendSaber =
      'assets/images/creator_center/share_friend_saber.png';
  static const friendMahmoud =
      'assets/images/creator_center/share_friend_mahmoud.png';
  static const friendOmar =
      'assets/images/creator_center/share_friend_omar.png';
  static const friendYoussef =
      'assets/images/creator_center/share_friend_youssef.png';
  static const friendSaif =
      'assets/images/creator_center/share_friend_saif.png';
  static const badgeWhatsApp =
      'assets/images/creator_center/share_social_badge_whatsapp.png';
  static const badgeTelegram =
      'assets/images/creator_center/share_social_badge_telegram.png';
  static const badgeFacebook =
      'assets/images/creator_center/share_social_badge_facebook.png';
  static const socialWhatsApp =
      'assets/images/creator_center/share_social_whatsapp.png';
  static const socialTelegram =
      'assets/images/creator_center/share_social_telegram.png';
  static const socialInstagram =
      'assets/images/creator_center/share_social_instagram.png';
  static const socialFacebook =
      'assets/images/creator_center/share_social_facebook.png';
  static const giftVariantA =
      'assets/images/creator_center/share_gift_variant_a.png';
  static const giftVariantB =
      'assets/images/creator_center/share_gift_variant_b.png';
}
