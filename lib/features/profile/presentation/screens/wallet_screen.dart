import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';

abstract final class _WalletFigmaAssets {
  static const headerBackground =
      'assets/svg/profile/wallet_header_background.svg';
  static const back = 'assets/svg/profile/wallet_arrow_sm_right.svg';
  static const reward = 'assets/images/profile/wallet_reward_figma.png';
  static const topUpEmoji = 'assets/images/profile/wallet_topup_emoji.png';
  static const successEmoji = 'assets/images/profile/wallet_success_emoji.png';
  static const failedEmoji = 'assets/images/profile/wallet_failed_emoji.png';
  static const withdraw = 'assets/svg/profile/wallet_table_list_alt.svg';
  static const points = 'assets/svg/profile/wallet_coin.svg';
  static const cards = 'assets/svg/profile/wallet_credit_card.svg';
  static const topUp = 'assets/svg/profile/wallet_wallet_plus.svg';
  static const chevron =
      'assets/svg/profile/wallet_icons_outline_chev_right.svg';
  static const orders = 'assets/svg/profile/wallet_cart_shopping_fast.svg';
  static const favorite = 'assets/svg/profile/wallet_heart_alt.svg';
  static const reviews = 'assets/svg/profile/wallet_star_sharp.svg';
  static const success = 'assets/svg/profile/wallet_circle_check.svg';
  static const failed = 'assets/svg/profile/wallet_circle_xmark.svg';
  static const info = 'assets/svg/profile/wallet_circle_information.svg';
}

String _formatMoney(num value) {
  final amount = value.toDouble();
  final normalized = amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return normalized.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}

String _digitsOnly(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

class WalletScreen extends StatefulWidget {
  const WalletScreen({
    super.key,
    this.initialFilter = 'الكل',
    this.highlightTransactionTitle,
  });

  final String initialFilter;
  final String? highlightTransactionTitle;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double _balance = 1800;
  int _points = 2160;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final launchTarget =
          '${widget.initialFilter} ${widget.highlightTransactionTitle ?? ''}';
      if (launchTarget.contains('طلب سحب') ||
          launchTarget.contains('سحب الرصيد')) {
        _withdrawBalance();
        return;
      }
      if (launchTarget.contains('سجل السحب') ||
          launchTarget.contains('أرباح الإحالة')) {
        _openWithdrawHistory();
      }
    });
  }

  Future<void> _copyWalletId(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: 'SUMI-WALLET-1024'));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ رقم المحفظة')));
  }

  Future<void> _withdrawBalance() async {
    final amount = await Navigator.of(context).push<double>(
      MaterialPageRoute<double>(
        builder: (_) => _WalletWithdrawScreen(balance: _balance),
      ),
    );
    if (!mounted || amount == null || amount <= 0) {
      return;
    }

    setState(() => _balance -= amount);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تسجيل طلب سحب ${_formatMoney(amount)} ريال للمراجعة'),
      ),
    );
  }

  void _openWithdrawHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const _WalletWithdrawHistoryScreen(),
      ),
    );
  }

  void _openPayments() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const _WalletCardsScreen()));
  }

  void _openOrders() {
    Navigator.of(context).pushNamed(AppRoutes.orderTracking);
  }

  void _openFavorites() {
    Navigator.of(context).pushNamed(AppRoutes.search);
  }

  void _openReviews() {
    Navigator.of(context).pushNamed(AppRoutes.storeReviews);
  }

  Future<void> _openTopUpFlow() async {
    final amount = await Navigator.of(context).push<double>(
      MaterialPageRoute<double>(
        builder: (_) => _WalletTopUpAmountScreen(currentBalance: _balance),
      ),
    );
    if (!mounted || amount == null || amount <= 0) {
      return;
    }

    setState(() {
      _balance += amount;
      _points += (amount / 10).round();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم شحن المحفظة بقيمة ${_formatMoney(amount)} ريال'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 405,
            child: SvgPicture.asset(
              _WalletFigmaAssets.headerBackground,
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 13, 24, 34),
              children: [
                _WalletHeader(onCopy: () => _copyWalletId(context)),
                const SizedBox(height: 34),
                _WalletHero(
                  balance: _balance,
                  points: _points,
                  onWithdraw: _withdrawBalance,
                  onPointsTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.creatorPoints),
                  onCardsTap: _openPayments,
                  onTopUpTap: _openTopUpFlow,
                ),
                const SizedBox(height: 46),
                _WalletMenuSection(
                  onOrdersTap: _openOrders,
                  onFavoritesTap: _openFavorites,
                  onReviewsTap: _openReviews,
                  onWithdrawHistoryTap: _openWithdrawHistory,
                ),
                const SizedBox(height: 28),
                const _WalletTransactionSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletHeader extends StatelessWidget {
  const _WalletHeader({required this.onCopy});

  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _WalletCircleButton(
          backgroundColor: AppColors.primaryDark,
          borderColor: Colors.transparent,
          onTap: () => Navigator.of(context).maybePop(),
          child: SvgPicture.asset(
            _WalletFigmaAssets.back,
            width: 24,
            height: 24,
          ),
        ),
        const Spacer(),
        Text(
          'المحفظة ونقاط المكافآت',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            height: 1.39,
          ),
        ),
        const Spacer(),
        _WalletCircleButton(
          backgroundColor: AppColors.primaryDark,
          borderColor: Colors.transparent,
          onTap: onCopy,
          child: const Icon(Icons.link_rounded, color: Colors.white, size: 18),
        ),
      ],
    );
  }
}

class _WalletHero extends StatelessWidget {
  const _WalletHero({
    required this.balance,
    required this.points,
    required this.onWithdraw,
    required this.onPointsTap,
    required this.onCardsTap,
    required this.onTopUpTap,
  });

  final double balance;
  final int points;
  final VoidCallback onWithdraw;
  final VoidCallback onPointsTap;
  final VoidCallback onCardsTap;
  final VoidCallback onTopUpTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 184,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'رصيدك الحالى',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.placeholder,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.39,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${_formatMoney(balance)} ريال',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 104,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'نقاط المكافآت لديك',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.placeholder,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Image.asset(
                        _WalletFigmaAssets.reward,
                        width: 24,
                        height: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$points',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 38),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _WalletActionItem(
              label: 'سحب الرصيد',
              svgAsset: _WalletFigmaAssets.withdraw,
              onTap: onWithdraw,
            ),
            _WalletActionItem(
              label: 'نقاط المكافآت',
              svgAsset: _WalletFigmaAssets.points,
              onTap: onPointsTap,
            ),
            _WalletActionItem(
              label: 'بطاقات الدفع',
              svgAsset: _WalletFigmaAssets.cards,
              onTap: onCardsTap,
            ),
            _WalletActionItem(
              label: 'شحن المحفظة',
              svgAsset: _WalletFigmaAssets.topUp,
              onTap: onTopUpTap,
            ),
          ],
        ),
      ],
    );
  }
}

class _WalletActionItem extends StatelessWidget {
  const _WalletActionItem({
    required this.label,
    required this.svgAsset,
    required this.onTap,
  });

  final String label;
  final String svgAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            _WalletCircleButton(
              size: 60,
              backgroundColor: const Color(0xFF5C277C),
              borderColor: AppColors.primarySurface,
              onTap: onTap,
              child: SvgPicture.asset(svgAsset, width: 24, height: 24),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primarySurface,
                fontSize: 10,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletMenuSection extends StatelessWidget {
  const _WalletMenuSection({
    required this.onOrdersTap,
    required this.onFavoritesTap,
    required this.onReviewsTap,
    required this.onWithdrawHistoryTap,
  });

  final VoidCallback onOrdersTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onReviewsTap;
  final VoidCallback onWithdrawHistoryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المزيد',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 14),
        _WalletMenuTile(
          title: 'سجل السحب',
          subtitle: 'متابعة طلبات السحب والرصيد تحت التسوية.',
          svgAsset: _WalletFigmaAssets.withdraw,
          onTap: onWithdrawHistoryTap,
        ),
        _WalletMenuTile(
          title: 'طلبات الشراء',
          subtitle: 'متابعة طلبات الشراء وتتبع عمليات الشحن.',
          svgAsset: _WalletFigmaAssets.orders,
          onTap: onOrdersTap,
        ),
        _WalletMenuTile(
          title: 'المفضلة',
          subtitle: 'تصفح الفئات وضيف عروضك المفضلة هنا',
          svgAsset: _WalletFigmaAssets.favorite,
          onTap: onFavoritesTap,
        ),
        _WalletMenuTile(
          title: 'المراجعات',
          subtitle: 'مراجعاتك على اخر الحجوزات.',
          svgAsset: _WalletFigmaAssets.reviews,
          onTap: onReviewsTap,
        ),
      ],
    );
  }
}

class _WalletMenuTile extends StatelessWidget {
  const _WalletMenuTile({
    required this.title,
    required this.subtitle,
    required this.svgAsset,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String svgAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(svgAsset, width: 24, height: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.title,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF9DA2A7),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            SvgPicture.asset(_WalletFigmaAssets.chevron, width: 16, height: 16),
          ],
        ),
      ),
    );
  }
}

class _WalletTransactionSection extends StatelessWidget {
  const _WalletTransactionSection();

  @override
  Widget build(BuildContext context) {
    const entries = [
      _WalletNotificationData(
        title: 'تم دفع حجز موعد',
        amount: '490 ريال تكلفة الحجز',
        time: 'يوم الاربعاء 15 مارس 2024 . الساعة 02:24',
        icon: _WalletFigmaAssets.success,
        background: Color(0xFFDDFAF2),
        amountColor: Color(0xFF1AB385),
      ),
      _WalletNotificationData(
        title: 'تم دفع حجز موعد مع أحمد ابراهيم اليوم',
        amount: '460 ريال تكلفة الحجز',
        time: '6 دقائق',
        icon: _WalletFigmaAssets.success,
        background: Color(0xFFDDFAF2),
        amountColor: Color(0xFF1AB385),
      ),
      _WalletNotificationData(
        title: 'تم الغاء الحجز وارجاع المبلغ فى المحفظة لديك',
        amount:
            'تم رد مبلغ 100 ريال  الى المحفظة وخصم 10 ريال قيمة الغاء الحجز',
        time: 'قمت بالغاء الحجز يوم الاربعاء',
        icon: _WalletFigmaAssets.failed,
        background: Color(0xFFFADCDF),
        amountColor: Color(0xFFD01B2D),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'معاملاتك السابقة خلال الشهر',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textMuted,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        ...entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: _WalletNotification(entry: entry),
          ),
        ),
      ],
    );
  }
}

class _WalletWithdrawHistoryScreen extends StatelessWidget {
  const _WalletWithdrawHistoryScreen();

  static const _entries = <_WalletWithdrawHistoryEntry>[
    _WalletWithdrawHistoryEntry(
      title: 'تم سحب 5900 ريال بنجاح من رصيدك',
      amount: 'المبلغ 5900 رس',
      time: 'يوم الاربعاء 15 مارس 2024 . الساعة 02:24',
      icon: _WalletFigmaAssets.success,
      background: Color(0x80DDFAF2),
      iconColor: Color(0xFF1AB385),
    ),
    _WalletWithdrawHistoryEntry(
      title: '500 ريال رصيد تحت التسوية ..',
      amount:
          'يتم مراجعة رصيد المعاملات من البنك لضمان سلامة المعاملات فى التطبيق',
      time: 'يوم الاربعاء 15 مارس 2024 . الساعة 02:24',
      icon: _WalletFigmaAssets.info,
      background: Color(0xFFFFEED9),
      iconColor: Color(0xFFFEAA43),
      isPending: true,
    ),
    _WalletWithdrawHistoryEntry(
      title: 'تم سحب 5900 ريال بنجاح من رصيدك',
      amount: 'المبلغ 5900 رس',
      time: 'يوم الاربعاء 15 مارس 2024 . الساعة 02:24',
      icon: _WalletFigmaAssets.success,
      background: Color(0x80DDFAF2),
      iconColor: Color(0xFF1AB385),
    ),
    _WalletWithdrawHistoryEntry(
      title: 'تم سحب 5900 ريال بنجاح من رصيدك',
      amount: 'المبلغ 5900 رس',
      time: 'يوم الاربعاء 15 مارس 2024 . الساعة 02:24',
      icon: _WalletFigmaAssets.success,
      background: Color(0x80DDFAF2),
      iconColor: Color(0xFF1AB385),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                child: _WalletFlowHeader(
                  title: 'سجل السحب',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 34),
                  itemCount: _entries.length + 1,
                  separatorBuilder: (context, index) => index == 0
                      ? const SizedBox(height: 24)
                      : const _Divider(),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Text(
                        'معاملاتك السابقة خلال الشهر',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.title,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1.5,
                        ),
                      );
                    }
                    return _WalletWithdrawHistoryTile(
                      entry: _entries[index - 1],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletWithdrawHistoryEntry {
  const _WalletWithdrawHistoryEntry({
    required this.title,
    required this.amount,
    required this.time,
    required this.icon,
    required this.background,
    required this.iconColor,
    this.isPending = false,
  });

  final String title;
  final String amount;
  final String time;
  final String icon;
  final Color background;
  final Color iconColor;
  final bool isPending;
}

class _WalletWithdrawHistoryTile extends StatelessWidget {
  const _WalletWithdrawHistoryTile({required this.entry});

  final _WalletWithdrawHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: entry.background,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: SvgPicture.asset(
            entry.icon,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(entry.iconColor, BlendMode.srcIn),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.title,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                entry.amount,
                textAlign: TextAlign.right,
                maxLines: entry.isPending ? 3 : 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: entry.isPending
                      ? AppColors.textMuted
                      : const Color(0xFF1AB385),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                entry.time,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF9DA2A7),
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: const Color(0xFFE2E6EE));
  }
}

class _WalletNotificationData {
  const _WalletNotificationData({
    required this.title,
    required this.amount,
    required this.time,
    required this.icon,
    required this.background,
    required this.amountColor,
  });

  final String title;
  final String amount;
  final String time;
  final String icon;
  final Color background;
  final Color amountColor;
}

class _WalletNotification extends StatelessWidget {
  const _WalletNotification({required this.entry});

  final _WalletNotificationData entry;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: entry.background,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: SvgPicture.asset(entry.icon, width: 24, height: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.title,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                entry.amount,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: entry.amountColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                entry.time,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF9DA2A7),
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WalletTopUpAmountScreen extends StatefulWidget {
  const _WalletTopUpAmountScreen({required this.currentBalance});

  final double currentBalance;

  @override
  State<_WalletTopUpAmountScreen> createState() =>
      _WalletTopUpAmountScreenState();
}

class _WalletTopUpAmountScreenState extends State<_WalletTopUpAmountScreen> {
  static const double _minAmount = 100;
  static const double _maxAmount = 50000;

  String _digits = '1000';

  double get _amount => double.tryParse(_digits) ?? 0;

  bool get _canContinue => _amount >= _minAmount && _amount <= _maxAmount;

  void _handleKey(String key) {
    setState(() {
      if (key == 'back') {
        _digits = _digits.length <= 1
            ? ''
            : _digits.substring(0, _digits.length - 1);
        return;
      }

      if (key == '*') {
        return;
      }

      if (_digits.length >= 5) {
        return;
      }

      _digits = _digits == '0' ? key : '$_digits$key';
    });
  }

  Future<void> _continueToPayment() async {
    if (!_canContinue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('قيمة الشحن من 100 ريال حتى 50,000 ريال')),
      );
      return;
    }

    final paidAmount = await Navigator.of(context).push<double>(
      MaterialPageRoute<double>(
        builder: (_) => _WalletTopUpPaymentScreen(
          amount: _amount,
          currentBalance: widget.currentBalance,
        ),
      ),
    );
    if (!mounted || paidAmount == null) {
      return;
    }

    Navigator.of(context).pop(paidAmount);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                child: _WalletFlowHeader(
                  title: 'شحن المحفظة',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Image.asset(
                          _WalletFigmaAssets.topUpEmoji,
                          width: 177,
                          height: 177,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        'قيمة الشحن',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.title,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _WalletAmountInput(amount: _amount),
                      const SizedBox(height: 10),
                      Text(
                        'الحد الأدنى للشحن 100 ريال والحد الأقصى 50,000 ريال',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 28),
                      _WalletPrimaryButton(
                        label: 'شحن',
                        onPressed: _canContinue ? _continueToPayment : null,
                      ),
                    ],
                  ),
                ),
              ),
              _WalletNumericKeypad(onKey: _handleKey),
            ],
          ),
        ),
      ),
    );
  }
}

enum _WalletSheetAction { primary, secondary }

class _WalletTopUpPaymentScreen extends StatefulWidget {
  const _WalletTopUpPaymentScreen({
    required this.amount,
    required this.currentBalance,
  });

  final double amount;
  final double currentBalance;

  @override
  State<_WalletTopUpPaymentScreen> createState() =>
      _WalletTopUpPaymentScreenState();
}

class _WalletTopUpPaymentScreenState extends State<_WalletTopUpPaymentScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _cardController;
  late final TextEditingController _expiryController;
  late final TextEditingController _cvvController;

  bool _saveCard = true;

  String get _cardDigits => _digitsOnly(_cardController.text);

  bool get _canConfirm {
    final expiry = _expiryController.text.trim();
    final cvv = _cvvController.text.trim();
    return _nameController.text.trim().isNotEmpty &&
        _cardDigits.length >= 12 &&
        RegExp(r'^\d{2}/\d{2}$').hasMatch(expiry) &&
        RegExp(r'^\d{3,4}$').hasMatch(cvv);
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'أحمد ابراهيم');
    _cardController = TextEditingController(text: '5608 2652 2230 1658');
    _expiryController = TextEditingController(text: '28/04');
    _cvvController = TextEditingController(text: '622');
    for (final controller in [
      _nameController,
      _cardController,
      _expiryController,
      _cvvController,
    ]) {
      controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _nameController,
      _cardController,
      _expiryController,
      _cvvController,
    ]) {
      controller.removeListener(_refresh);
      controller.dispose();
    }
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _confirm() async {
    if (!_canConfirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكمل بيانات بطاقة الدفع أولا')),
      );
      return;
    }

    final approved =
        _cardDigits.endsWith('1658') && _cvvController.text.trim() == '622';
    final action = await showModalBottomSheet<_WalletSheetAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WalletResultSheet(
        imageAsset: approved
            ? _WalletFigmaAssets.successEmoji
            : _WalletFigmaAssets.failedEmoji,
        title: approved ? 'تمت عملية الشحن بنجاح!' : 'فشل عملية الدفع',
        message: approved
            ? 'رصيدك الآن ${_formatMoney(widget.currentBalance + widget.amount)} ريال، ويمكنك الآن إجراء الحجوزات بسهولة أكبر.'
            : 'حاول مرة أخرى أو استخدم طريقة دفع مختلفة',
        primaryLabel: approved ? 'المحفظة' : 'اعادة المحاولة',
        secondaryLabel: approved ? null : 'الاتصال بالدعم',
      ),
    );
    if (!mounted || action == null) {
      return;
    }

    if (approved && action == _WalletSheetAction.primary) {
      Navigator.of(context).pop(widget.amount);
      return;
    }

    if (!approved && action == _WalletSheetAction.secondary) {
      Navigator.of(context).pushNamed(AppRoutes.helpCenter);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chargedAmount = widget.amount + 52;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                child: _WalletFlowHeader(
                  title: 'الدفع و شحن المحفظة',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 34, 24, 24),
                  children: [
                    _WalletPaymentAmountHeader(
                      amount: widget.amount,
                      chargedAmount: chargedAmount,
                    ),
                    const SizedBox(height: 34),
                    const _WalletPaymentMethodTile(),
                    const SizedBox(height: 28),
                    Text(
                      'بيانات بطاقة الدفع',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _WalletPaymentField(
                      controller: _nameController,
                      hintText: 'الاسم على البطاقة',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 14),
                    _WalletPaymentField(
                      controller: _cardController,
                      hintText: 'رقم الحساب',
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      maxLength: 19,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                      ],
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _WalletPaymentField(
                            controller: _expiryController,
                            hintText: 'تاريخ البطاقة مثال 27/05*',
                            keyboardType: TextInputType.datetime,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            maxLength: 5,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9/]'),
                              ),
                            ],
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _WalletPaymentField(
                            controller: _cvvController,
                            hintText: 'الرقم السري المدون على ظهر البطاقة',
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _confirm(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _WalletSaveCardCheck(
                      value: _saveCard,
                      onChanged: (value) => setState(() => _saveCard = value),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: _WalletPrimaryButton(
            label: 'تاكيد',
            onPressed: _canConfirm ? _confirm : null,
          ),
        ),
      ),
    );
  }
}

class _WalletFlowHeader extends StatelessWidget {
  const _WalletFlowHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: Row(
        children: [
          _WalletCircleButton(
            backgroundColor: Colors.white,
            borderColor: AppColors.border,
            onTap: onBack,
            child: SvgPicture.asset(
              _WalletFigmaAssets.back,
              width: 24,
              height: 24,
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                height: 1.39,
              ),
            ),
          ),
          const SizedBox(width: 55),
        ],
      ),
    );
  }
}

class _WalletAmountInput extends StatelessWidget {
  const _WalletAmountInput({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.payments_outlined,
              color: AppColors.primary,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${_formatMoney(amount)} ريال',
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.title,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletPaymentAmountHeader extends StatelessWidget {
  const _WalletPaymentAmountHeader({
    required this.amount,
    required this.chargedAmount,
  });

  final double amount;
  final double chargedAmount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatMoney(amount),
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppColors.title,
                  fontSize: 46,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Text(
                  'ريال',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'يتم خصم من بطاقتك ${_formatMoney(chargedAmount)} ريال',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSoft,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _WalletPaymentMethodTile extends StatelessWidget {
  const _WalletPaymentMethodTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.credit_card_rounded,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'الشحن باستخدام الفيزا',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
                children: const [
                  TextSpan(
                    text: 'VI',
                    style: TextStyle(color: Color(0xFF214F9A)),
                  ),
                  TextSpan(
                    text: 'SA',
                    style: TextStyle(color: Color(0xFFF5A623)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletPaymentField extends StatelessWidget {
  const _WalletPaymentField({
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.textDirection = TextDirection.rtl,
    this.textAlign = TextAlign.right,
    this.inputFormatters,
    this.maxLength,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final TextDirection textDirection;
  final TextAlign textAlign;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: Directionality(
        textDirection: textDirection,
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          textAlign: textAlign,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            border: InputBorder.none,
            isCollapsed: true,
            counterText: '',
            hintText: hintText,
            hintTextDirection: TextDirection.rtl,
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSoft,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _WalletSaveCardCheck extends StatelessWidget {
  const _WalletSaveCardCheck({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Checkbox(
                value: value,
                onChanged: (next) => onChanged(next ?? false),
                activeColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                side: const BorderSide(color: AppColors.border, width: 1.4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'احتفظ ببطاقة الدفع لاستخدامها فى العمليات القادمة',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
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

class _WalletPrimaryButton extends StatelessWidget {
  const _WalletPrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: const Color(0xFFB6C3CD),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            height: 1.4,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class _WalletNumericKeypad extends StatelessWidget {
  const _WalletNumericKeypad({required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['*', '0', 'back'],
    ];

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: rows
              .map(
                (row) => Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: row
                        .map(
                          (key) => Expanded(
                            child: _WalletKeypadButton(
                              value: key,
                              onTap: () => onKey(key),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _WalletKeypadButton extends StatelessWidget {
  const _WalletKeypadButton({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 48,
          child: Center(
            child: value == 'back'
                ? const Icon(
                    Icons.backspace_outlined,
                    color: AppColors.title,
                    size: 22,
                  )
                : Text(
                    value,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.title,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _WalletResultSheet extends StatelessWidget {
  const _WalletResultSheet({
    required this.imageAsset,
    required this.title,
    required this.message,
    required this.primaryLabel,
    this.sheetTitle,
    this.secondaryLabel,
  });

  final String imageAsset;
  final String title;
  final String message;
  final String primaryLabel;
  final String? sheetTitle;
  final String? secondaryLabel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 15, 24, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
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
            const SizedBox(height: 6),
            if (sheetTitle == null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.placeholder,
                  ),
                ),
              )
            else
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.placeholder,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      sheetTitle!,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.title,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            Image.asset(imageAsset, width: 130, height: 130),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF2B2F4E),
                fontSize: 24,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 40),
            if (secondaryLabel == null)
              _WalletPrimaryButton(
                label: primaryLabel,
                onPressed: () =>
                    Navigator.of(context).pop(_WalletSheetAction.primary),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _WalletPrimaryButton(
                      label: primaryLabel,
                      onPressed: () =>
                          Navigator.of(context).pop(_WalletSheetAction.primary),
                    ),
                  ),
                  const SizedBox(width: 22),
                  Expanded(
                    child: _WalletOutlineButton(
                      label: secondaryLabel!,
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(_WalletSheetAction.secondary),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _WalletCardsScreen extends StatefulWidget {
  const _WalletCardsScreen();

  @override
  State<_WalletCardsScreen> createState() => _WalletCardsScreenState();
}

class _WalletCardsScreenState extends State<_WalletCardsScreen> {
  final List<_WalletPaymentCardData> _cards = [
    const _WalletPaymentCardData(last4: '1275', isPrimary: true),
    const _WalletPaymentCardData(last4: '3452'),
    const _WalletPaymentCardData(last4: '3452'),
  ];

  void _setPrimary(int index) {
    setState(() {
      for (var i = 0; i < _cards.length; i++) {
        _cards[i] = _cards[i].copyWith(isPrimary: i == index);
      }
    });
  }

  Future<void> _confirmDelete(int index) async {
    final action = await showModalBottomSheet<_WalletSheetAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _WalletResultSheet(
        imageAsset: _WalletFigmaAssets.failedEmoji,
        title: 'تحتاج الى حذف البطاقة!',
        message: 'من الافضل الاحتفاظ بالبطاقة لتسريع عملية الدفع مستقبلا',
        primaryLabel: 'حذف البطاقة',
        secondaryLabel: 'الغاء',
      ),
    );
    if (!mounted || action != _WalletSheetAction.primary) {
      return;
    }

    setState(() {
      final removedWasPrimary = _cards[index].isPrimary;
      _cards.removeAt(index);
      if (removedWasPrimary && _cards.isNotEmpty) {
        _cards[0] = _cards[0].copyWith(isPrimary: true);
      }
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم حذف البطاقة')));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                child: _WalletFlowHeader(
                  title: 'بطاقات الدفع',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: _cards.isEmpty
                    ? Center(
                        child: Text(
                          'لا توجد بطاقات دفع محفوظة',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 19, 24, 34),
                        itemCount: _cards.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 20),
                        itemBuilder: (context, index) => _WalletPaymentCardTile(
                          card: _cards[index],
                          onSelect: () => _setPrimary(index),
                          onDelete: () => _confirmDelete(index),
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

class _WalletPaymentCardData {
  const _WalletPaymentCardData({required this.last4, this.isPrimary = false});

  final String last4;
  final bool isPrimary;

  _WalletPaymentCardData copyWith({bool? isPrimary}) {
    return _WalletPaymentCardData(
      last4: last4,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  String get maskedNumber => '•••• •••• •••• •••• $last4';
}

class _WalletPaymentCardTile extends StatelessWidget {
  const _WalletPaymentCardTile({
    required this.card,
    required this.onSelect,
    required this.onDelete,
  });

  final _WalletPaymentCardData card;
  final VoidCallback onSelect;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 19, 20, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBackground),
        ),
        child: Column(
          children: [
            Row(
              children: [
                _WalletVisaMark(isMastercard: card.last4 == '1275'),
                const SizedBox(width: 11),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      card.maskedNumber,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF353A62),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.textSoft,
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(height: 1, color: AppColors.cardBackground),
            const SizedBox(height: 14),
            Row(
              children: [
                _WalletCardSelectionMark(isSelected: card.isPrimary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'البطاقة الاساسية',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.disabled,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.39,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletVisaMark extends StatelessWidget {
  const _WalletVisaMark({required this.isMastercard});

  final bool isMastercard;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: isMastercard
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEB001B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(-6, 0),
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF79E1B).withValues(alpha: 0.88),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              )
            : RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                  children: const [
                    TextSpan(
                      text: 'VI',
                      style: TextStyle(color: Color(0xFF214F9A)),
                    ),
                    TextSpan(
                      text: 'SA',
                      style: TextStyle(color: Color(0xFFF5A623)),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _WalletCardSelectionMark extends StatelessWidget {
  const _WalletCardSelectionMark({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : Colors.white,
        shape: BoxShape.circle,
        border: isSelected ? null : Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
          : null,
    );
  }
}

enum _WalletPayoutMethodType { bank, card }

class _WalletPayoutMethod {
  const _WalletPayoutMethod({
    required this.type,
    required this.title,
    required this.details,
  });

  final _WalletPayoutMethodType type;
  final String title;
  final String details;
}

class _WalletPayoutMethodScreen extends StatefulWidget {
  const _WalletPayoutMethodScreen();

  @override
  State<_WalletPayoutMethodScreen> createState() =>
      _WalletPayoutMethodScreenState();
}

class _WalletPayoutMethodScreenState extends State<_WalletPayoutMethodScreen> {
  late final TextEditingController _cardNameController;
  late final TextEditingController _cardNumberController;
  late final TextEditingController _cardExpiryController;
  late final TextEditingController _cardCvvController;
  late final TextEditingController _ibanController;
  late final TextEditingController _phoneController;
  late final TextEditingController _billingController;
  late final TextEditingController _bankNameController;

  _WalletPayoutMethodType _type = _WalletPayoutMethodType.bank;
  bool _isPrimary = false;
  String _countryLabel = 'مصر (+20)';

  bool get _canConfirm {
    if (!_isPrimary) {
      return false;
    }

    if (_type == _WalletPayoutMethodType.card) {
      return _cardNameController.text.trim().isNotEmpty &&
          _digitsOnly(_cardNumberController.text).length >= 12 &&
          RegExp(
            r'^\d{2}/\d{2}$',
          ).hasMatch(_cardExpiryController.text.trim()) &&
          RegExp(r'^\d{3,4}$').hasMatch(_cardCvvController.text.trim());
    }

    return _ibanController.text.trim().length >= 12 &&
        _digitsOnly(_phoneController.text).length >= 8 &&
        _billingController.text.trim().isNotEmpty &&
        _bankNameController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _cardNameController = TextEditingController();
    _cardNumberController = TextEditingController();
    _cardExpiryController = TextEditingController();
    _cardCvvController = TextEditingController();
    _ibanController = TextEditingController();
    _phoneController = TextEditingController();
    _billingController = TextEditingController();
    _bankNameController = TextEditingController();

    for (final controller in _controllers) {
      controller.addListener(_refresh);
    }
  }

  List<TextEditingController> get _controllers => [
    _cardNameController,
    _cardNumberController,
    _cardExpiryController,
    _cardCvvController,
    _ibanController,
    _phoneController,
    _billingController,
    _bankNameController,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.removeListener(_refresh);
      controller.dispose();
    }
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _selectType() async {
    final selected = await showModalBottomSheet<_WalletPayoutMethodType>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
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
              const SizedBox(height: 18),
              _WalletPayoutTypeOption(
                label: 'حساب بنكي',
                icon: Icons.account_balance_outlined,
                isSelected: _type == _WalletPayoutMethodType.bank,
                onTap: () =>
                    Navigator.of(context).pop(_WalletPayoutMethodType.bank),
              ),
              const SizedBox(height: 12),
              _WalletPayoutTypeOption(
                label: 'بطاقة بنكية',
                icon: Icons.credit_card_rounded,
                isSelected: _type == _WalletPayoutMethodType.card,
                onTap: () =>
                    Navigator.of(context).pop(_WalletPayoutMethodType.card),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || selected == _type) {
      return;
    }

    setState(() => _type = selected);
  }

  void _toggleCountry() {
    setState(() {
      _countryLabel = _countryLabel.startsWith('مصر')
          ? 'السعودية (+20)'
          : 'مصر (+20)';
    });
  }

  Future<void> _confirm() async {
    if (!_canConfirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اكمل البيانات وحددها كطريقة السحب الاساسية'),
        ),
      );
      return;
    }

    final isBank = _type == _WalletPayoutMethodType.bank;
    final action = await showModalBottomSheet<_WalletSheetAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WalletResultSheet(
        imageAsset: _WalletFigmaAssets.successEmoji,
        title: isBank ? 'تم تفعيل حسابك البنكي' : 'تم ربط البطاقة البنكية',
        message: isBank
            ? 'يمكنك الان سحب رصيدك المتاح من خلال حسابك البنكي بسهولة اطلب السحب'
            : 'يمكنك الان سحب رصيدك المتاح من خلال بطاقتك البنكية بسهولة',
        primaryLabel: 'موافق',
      ),
    );
    if (!mounted || action != _WalletSheetAction.primary) {
      return;
    }

    Navigator.of(context).pop(_buildPayoutMethod());
  }

  _WalletPayoutMethod _buildPayoutMethod() {
    if (_type == _WalletPayoutMethodType.card) {
      final digits = _digitsOnly(_cardNumberController.text);
      final last4 = digits.length >= 4
          ? digits.substring(digits.length - 4)
          : '1275';
      return _WalletPayoutMethod(
        type: _WalletPayoutMethodType.card,
        title: 'السحب على بطاقتي رقم ****$last4',
        details: 'بطاقة بنكية',
      );
    }

    final digits = _digitsOnly(_ibanController.text);
    final prefix = digits.length >= 4 ? digits.substring(0, 4) : '1915';
    return _WalletPayoutMethod(
      type: _WalletPayoutMethodType.bank,
      title: 'السحب على حسابي رقم $prefix******',
      details: 'حساب بنكي',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBank = _type == _WalletPayoutMethodType.bank;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                child: _WalletFlowHeader(
                  title: 'ربط بطاقة أو حساب بنكي',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                  children: [
                    _WalletPayoutTypeSelector(
                      label: isBank ? 'حساب بنكي' : 'بطاقة بنكية',
                      icon: isBank
                          ? Icons.account_balance_outlined
                          : Icons.credit_card_rounded,
                      onTap: _selectType,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isBank ? 'بيانات الحساب البنكي' : 'بيانات بطاقة الدفع',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (isBank) ...[
                      _WalletPaymentField(
                        controller: _ibanController,
                        hintText: 'الرقم الدولي للحساب البنكي (IBAN)',
                        keyboardType: TextInputType.text,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _WalletPhonePayoutField(
                        controller: _phoneController,
                        countryLabel: _countryLabel,
                        onCountryTap: _toggleCountry,
                      ),
                      const SizedBox(height: 14),
                      _WalletPaymentField(
                        controller: _billingController,
                        hintText: 'عنوان الفواتير',
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _WalletPaymentField(
                        controller: _bankNameController,
                        hintText: 'الاسم المسجَّل في حسابك البنكي',
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _confirm(),
                      ),
                    ] else ...[
                      _WalletPaymentField(
                        controller: _cardNameController,
                        hintText: 'الاسم على البطاقة',
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _WalletPaymentField(
                        controller: _cardNumberController,
                        hintText: 'رقم الحساب',
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        maxLength: 19,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                        ],
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _WalletPaymentField(
                        controller: _cardExpiryController,
                        hintText: 'تاريخ البطاقة مثال 27/05*',
                        keyboardType: TextInputType.datetime,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        maxLength: 5,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                        ],
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                      _WalletPaymentField(
                        controller: _cardCvvController,
                        hintText: 'الرقم السري المدون على ظهر البطاقة',
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        maxLength: 4,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _confirm(),
                      ),
                    ],
                    const SizedBox(height: 18),
                    _WalletPrimaryPayoutCheck(
                      value: _isPrimary,
                      onChanged: (value) => setState(() => _isPrimary = value),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: _WalletPrimaryButton(
            label: 'تاكيد',
            onPressed: _canConfirm ? _confirm : null,
          ),
        ),
      ),
    );
  }
}

class _WalletPayoutTypeSelector extends StatelessWidget {
  const _WalletPayoutTypeSelector({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primary,
              size: 26,
            ),
            const Spacer(),
            Text(
              label,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
            const SizedBox(width: 12),
            Icon(icon, color: AppColors.textMuted, size: 22),
          ],
        ),
      ),
    );
  }
}

class _WalletPayoutTypeOption extends StatelessWidget {
  const _WalletPayoutTypeOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            _WalletCardSelectionMark(isSelected: isSelected),
            const Spacer(),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isSelected ? AppColors.primary : AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletPhonePayoutField extends StatelessWidget {
  const _WalletPhonePayoutField({
    required this.controller,
    required this.countryLabel,
    required this.onCountryTap,
  });

  final TextEditingController controller;
  final String countryLabel;
  final VoidCallback onCountryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  hintText: 'رقم الهاتف ',
                  hintTextDirection: TextDirection.rtl,
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.placeholder,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          InkWell(
            onTap: onCountryTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    countryLabel,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletPrimaryPayoutCheck extends StatelessWidget {
  const _WalletPrimaryPayoutCheck({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            _WalletCardSelectionMark(isSelected: value),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                'طريقة سحب الرصيد الاساسية',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSoft,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletWithdrawScreen extends StatefulWidget {
  const _WalletWithdrawScreen({required this.balance});

  final double balance;

  @override
  State<_WalletWithdrawScreen> createState() => _WalletWithdrawScreenState();
}

class _WalletWithdrawScreenState extends State<_WalletWithdrawScreen> {
  static const double _minAmount = 1000;
  static const double _maxAmount = 50000;

  String _digits = '1000';
  _WalletPayoutMethod? _payoutMethod = const _WalletPayoutMethod(
    type: _WalletPayoutMethodType.bank,
    title: 'السحب على حسابي رقم 1915******',
    details: 'حساب بنكي',
  );

  double get _amount => double.tryParse(_digits) ?? 0;

  bool get _canWithdraw =>
      _amount >= _minAmount &&
      _amount <= _maxAmount &&
      _amount <= widget.balance &&
      _payoutMethod != null;

  void _handleKey(String key) {
    setState(() {
      if (key == 'back') {
        _digits = _digits.length <= 1
            ? ''
            : _digits.substring(0, _digits.length - 1);
        return;
      }

      if (key == '*') {
        return;
      }

      if (_digits.length >= 5) {
        return;
      }

      _digits = _digits == '0' ? key : '$_digits$key';
    });
  }

  Future<void> _addPayoutMethod() async {
    final method = await Navigator.of(context).push<_WalletPayoutMethod>(
      MaterialPageRoute<_WalletPayoutMethod>(
        builder: (_) => const _WalletPayoutMethodScreen(),
      ),
    );
    if (!mounted || method == null) {
      return;
    }

    setState(() => _payoutMethod = method);
  }

  Future<void> _requestWithdraw() async {
    if (_payoutMethod == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('اضف حسابك البنكي أولا')));
      return;
    }

    if (_amount > widget.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('قيمة السحب أكبر من رصيد المحفظة')),
      );
      return;
    }

    if (_amount < _minAmount || _amount > _maxAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('قيمة السحب من 1,000 حتى 50,000 ريال')),
      );
      return;
    }

    final action = await showModalBottomSheet<_WalletSheetAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _WalletResultSheet(
        imageAsset: _WalletFigmaAssets.successEmoji,
        sheetTitle: 'هدية',
        title: 'تم طلب السحب بنجاح',
        message:
            'يحتاج الطلب من 3 ايام الى 5 ايام مراجعة وقد يتم قبول او رفض الطلب حسب قيمة رصيدك خلال الفترة',
        primaryLabel: 'موافق',
      ),
    );
    if (!mounted || action != _WalletSheetAction.primary) {
      return;
    }

    Navigator.of(context).pop(_amount);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 13, 24, 0),
                child: _WalletFlowHeader(
                  title: 'طلب سحب رصيد',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 34, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.payments_rounded,
                        color: AppColors.placeholder,
                        size: 103,
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'قيمة السحب',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.title,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _WalletWithdrawAmountInput(amount: _amount),
                      const SizedBox(height: 14),
                      Text(
                        'الحد الادني لسحب رصيد للمره الواحدة 1000 ريال\nالحد الاقصي لسحب رصيد للمره الواحده 50000 الف ريال',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSoft,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _WalletWithdrawDestinationTile(
                        method: _payoutMethod,
                        onPressed: _addPayoutMethod,
                      ),
                      const SizedBox(height: 32),
                      _WalletPrimaryButton(
                        label: 'طلب سحب',
                        onPressed: _canWithdraw ? _requestWithdraw : null,
                      ),
                    ],
                  ),
                ),
              ),
              _WalletNumericKeypad(onKey: _handleKey),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletWithdrawAmountInput extends StatelessWidget {
  const _WalletWithdrawAmountInput({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.monetization_on_outlined,
            color: AppColors.textMuted,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${_formatMoney(amount)} ريال',
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.placeholder,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletWithdrawDestinationTile extends StatelessWidget {
  const _WalletWithdrawDestinationTile({
    required this.method,
    required this.onPressed,
  });

  final _WalletPayoutMethod? method;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: method == null ? AppColors.primarySurface : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: method == null ? null : Border.all(color: AppColors.border),
        ),
        alignment: Alignment.center,
        child: method == null
            ? Text(
                'أضافة حسابي البنكي',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              )
            : Row(
                children: [
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      method!.title,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.title,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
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

class _WalletOutlineButton extends StatelessWidget {
  const _WalletOutlineButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSoft,
          side: const BorderSide(color: AppColors.textSoft),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

class _WalletCircleButton extends StatelessWidget {
  const _WalletCircleButton({
    required this.child,
    required this.onTap,
    this.size = 55,
    this.backgroundColor = Colors.white,
    this.borderColor = AppColors.border,
  });

  final Widget child;
  final VoidCallback onTap;
  final double size;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
