import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../profile/presentation/data/profile_data.dart';

class CreatorPointsScreen extends StatefulWidget {
  const CreatorPointsScreen({super.key});

  @override
  State<CreatorPointsScreen> createState() => _CreatorPointsScreenState();
}

class _CreatorPointsScreenState extends State<CreatorPointsScreen> {
  static const int _redeemPointsCost = 500;
  static const int _redeemWalletValue = 50;
  static const int _giftRewardPoints = 500;

  int _points = 2160;
  final Set<String> _claimedChallengeIds = <String>{};

  late final List<_RewardChallenge> _challenges = <_RewardChallenge>[
    const _RewardChallenge(
      id: 'first-store-order',
      title: 'تنفيذ أول طلب شراء من متاجر سومي المميزة',
      status: 'غير مكتمل بعد',
      rewardLabel: 'الجائزة : 500 نقطة',
      imageAsset: _RewardsAssets.storeChallenge,
      imageBackground: Color(0xFFFAF6FE),
      action: _RewardChallengeAction.store,
    ),
    const _RewardChallenge(
      id: 'profile-completed',
      title: 'أكمل بيانات ملفك الشخصي',
      status: 'مكتمل',
      rewardLabel: 'الجائزة : 500 نقطة',
      imageAsset: _RewardsAssets.profileChallenge,
      imageBackground: Color(0xFFDDFAF2),
      isCompleted: true,
      action: _RewardChallengeAction.claimGift,
    ),
    const _RewardChallenge(
      id: 'third-store-challenge',
      title: 'تنفيذ أول طلب شراء من متاجر سومي المميزة',
      status: 'التحدي الثالث',
      rewardLabel: 'الجائزة : 500 نقطة',
      imageAsset: _RewardsAssets.storeChallenge,
      imageBackground: Color(0xFFFAF6FE),
      action: _RewardChallengeAction.store,
    ),
    const _RewardChallenge(
      id: 'second-discount-challenge',
      title: 'استخدم بطاقة خصم سومي داخل المتجر',
      status: 'التحدي الثاني',
      rewardLabel: 'الجائزة : 500 نقطة',
      imageAsset: _RewardsAssets.profileChallenge,
      imageBackground: Color(0xFFFAF6FE),
      action: _RewardChallengeAction.discountCard,
    ),
    const _RewardChallenge(
      id: 'creator-profile-challenge',
      title: 'استكشف مركز المبدعين وفعّل حسابك',
      status: 'التحدي الثالث',
      rewardLabel: 'الجائزة : 500 نقطة',
      imageAsset: _RewardsAssets.creatorBadge,
      imageBackground: Color(0xFFFAF6FE),
      action: _RewardChallengeAction.creatorCenter,
      imageSize: 73,
    ),
    const _RewardChallenge(
      id: 'wallet-redeem-challenge',
      title: 'استبدل أول 500 نقطة في المحفظة',
      status: 'التحدي الثاني',
      rewardLabel: 'الجائزة : 500 نقطة',
      imageAsset: _RewardsAssets.creatorBadge,
      imageBackground: Color(0xFFFAF6FE),
      action: _RewardChallengeAction.redeem,
      imageSize: 73,
    ),
  ];

  void _openChallenge(_RewardChallenge challenge) {
    switch (challenge.action) {
      case _RewardChallengeAction.claimGift:
        _showGiftDialog(challenge);
      case _RewardChallengeAction.profileEdit:
        Navigator.of(context).pushNamed(AppRoutes.profileEdit);
      case _RewardChallengeAction.store:
        Navigator.of(context).pushNamed(AppRoutes.store);
      case _RewardChallengeAction.discountCard:
        Navigator.of(context).pushNamed(
          AppRoutes.discountCard,
          arguments: const DiscountCardScreenArgs(highlightHistory: true),
        );
      case _RewardChallengeAction.wallet:
        _openWallet(highlightReward: true);
      case _RewardChallengeAction.creatorCenter:
        Navigator.of(context).pushNamed(AppRoutes.creatorCenter);
      case _RewardChallengeAction.redeem:
        _showRedeemSheet();
    }
  }

  void _openWallet({bool highlightReward = false}) {
    Navigator.of(context).pushNamed(
      AppRoutes.wallet,
      arguments: WalletScreenArgs(
        initialFilter: 'الكل',
        highlightTransactionTitle: highlightReward
            ? 'استبدال نقاط المكافآت'
            : null,
      ),
    );
  }

  Future<void> _showRedeemSheet() async {
    final canRedeem = _points >= _redeemPointsCost;
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 26),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset(_RewardsAssets.giftSmall),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'استبدال نقاط المكافآت',
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.title,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$_redeemPointsCost نقطة = $_redeemWalletValue ريال تضاف إلى محفظتك.',
                            textAlign: TextAlign.right,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppColors.textMuted,
                                  height: 1.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: canRedeem
                      ? () => Navigator.of(sheetContext).pop('redeem')
                      : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.border,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    canRedeem ? 'تأكيد الاستبدال' : 'النقاط غير كافية',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop('wallet'),
                  child: const Text('فتح المحفظة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!mounted) {
      return;
    }
    if (action == 'redeem') {
      setState(() => _points -= _redeemPointsCost);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم استبدال 500 نقطة وإضافتها للمحفظة')),
      );
      _openWallet(highlightReward: true);
      return;
    }
    if (action == 'wallet') {
      _openWallet(highlightReward: true);
    }
  }

  Future<void> _showGiftDialog(_RewardChallenge challenge) async {
    final isClaimed = _claimedChallengeIds.contains(challenge.id);
    final action = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.42),
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 34),
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 30,
                  offset: Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(_RewardsAssets.giftDialog, width: 125, height: 125),
                const SizedBox(height: 12),
                Text(
                  'هدية',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isClaimed ? 'تم استلام الهدية' : 'رائع! اكتمل التحدي',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isClaimed
                      ? 'تمت إضافة $_giftRewardPoints نقطة إلى رصيدك سابقًا.'
                      : '${challenge.title} وحصلت على $_giftRewardPoints نقطة',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    height: 1.65,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop('claim'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    isClaimed ? 'عرض المحفظة' : 'استلام الهدية',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!mounted || action != 'claim') {
      return;
    }
    if (!isClaimed) {
      setState(() {
        _claimedChallengeIds.add(challenge.id);
        _points += _giftRewardPoints;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم استلام 500 نقطة')));
      return;
    }
    _openWallet(highlightReward: true);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _RewardsHeader(
                  points: _points,
                  onBack: () => Navigator.of(context).maybePop(),
                  onOpenWallet: () => _openWallet(highlightReward: true),
                  onProfileEdit: () =>
                      Navigator.of(context).pushNamed(AppRoutes.profileEdit),
                  onRedeem: _showRedeemSheet,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 26),
                sliver: SliverList(
                  delegate: SliverChildListDelegate.fixed([
                    const _SectionTitle('التحديات'),
                    const SizedBox(height: 8),
                    _ChallengesGrid(
                      challenges: _challenges,
                      claimedChallengeIds: _claimedChallengeIds,
                      onChallengeTap: _openChallenge,
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RewardsHeader extends StatelessWidget {
  const _RewardsHeader({
    required this.points,
    required this.onBack,
    required this.onOpenWallet,
    required this.onProfileEdit,
    required this.onRedeem,
  });

  final int points;
  final VoidCallback onBack;
  final VoidCallback onOpenWallet;
  final VoidCallback onProfileEdit;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final height = topInset + 448;

    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: 0,
            end: 0,
            top: 0,
            child: Container(height: topInset + 237, color: AppColors.primary),
          ),
          PositionedDirectional(
            start: 24,
            end: 24,
            top: topInset + 20,
            child: _HeaderNavigation(onBack: onBack),
          ),
          PositionedDirectional(
            start: 24,
            end: 24,
            top: topInset + 132,
            child: _PointsBalanceCard(points: points, onTap: onOpenWallet),
          ),
          PositionedDirectional(
            start: 24,
            end: 24,
            top: topInset + 270,
            child: _RedeemCard(
              onRedeem: onRedeem,
              onProfileEdit: onProfileEdit,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderNavigation extends StatelessWidget {
  const _HeaderNavigation({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _CircleButton(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.title,
              icon: Icons.arrow_forward_rounded,
              onTap: onBack,
            ),
          ),
          Center(
            child: Text(
              'الجوائز والتحديات',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ),
          const Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _ReceiptBadge(),
          ),
        ],
      ),
    );
  }
}

class _ReceiptBadge extends StatelessWidget {
  const _ReceiptBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 55,
      height: 55,
      decoration: const BoxDecoration(
        color: Color(0xFFC16BFF),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.receipt_long_rounded,
        color: Colors.white,
        size: 25,
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
    required this.onTap,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 55,
          height: 55,
          child: Icon(icon, color: foregroundColor, size: 25),
        ),
      ),
    );
  }
}

class _PointsBalanceCard extends StatelessWidget {
  const _PointsBalanceCard({required this.points, required this.onTap});

  final int points;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(11),
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          height: 119,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(11),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رصيد نقاط المكافآت',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$points نقطة',
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.title,
                            fontWeight: FontWeight.w900,
                            fontSize: 28,
                            height: 1.15,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Image.asset(_RewardsAssets.walletCoin, width: 75, height: 75),
            ],
          ),
        ),
      ),
    );
  }
}

class _RedeemCard extends StatelessWidget {
  const _RedeemCard({required this.onRedeem, required this.onProfileEdit});

  final VoidCallback onRedeem;
  final VoidCallback onProfileEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('أستبدل نقاطك!'),
        const SizedBox(height: 8),
        Material(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onProfileEdit,
            child: Container(
              height: 87,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBD9FB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset(_RewardsAssets.giftSmall),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أكمل بيانات ملفك الشخصي',
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                                height: 1.4,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '500 نقطة = 50 ريال',
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                height: 1.4,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: onRedeem,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(64, 44),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'أستبدال',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.right,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: AppColors.title,
        fontWeight: FontWeight.w800,
        fontSize: 16,
      ),
    );
  }
}

class _ChallengesGrid extends StatelessWidget {
  const _ChallengesGrid({
    required this.challenges,
    required this.claimedChallengeIds,
    required this.onChallengeTap,
  });

  final List<_RewardChallenge> challenges;
  final Set<String> claimedChallengeIds;
  final ValueChanged<_RewardChallenge> onChallengeTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.end,
          textDirection: TextDirection.rtl,
          children: [
            for (final challenge in challenges)
              _ChallengeCard(
                width: cardWidth,
                challenge: challenge,
                isClaimed: claimedChallengeIds.contains(challenge.id),
                onTap: () => onChallengeTap(challenge),
              ),
          ],
        );
      },
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.width,
    required this.challenge,
    required this.isClaimed,
    required this.onTap,
  });

  final double width;
  final _RewardChallenge challenge;
  final bool isClaimed;
  final VoidCallback onTap;

  bool get _showCompletedState => challenge.isCompleted || isClaimed;

  @override
  Widget build(BuildContext context) {
    final borderColor = _showCompletedState
        ? const Color(0xFF1ED29C)
        : const Color(0xFFF6F6F6);
    final topBackground = _showCompletedState
        ? const Color(0xFFDDFAF2)
        : challenge.imageBackground;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          width: width,
          height: 273,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: borderColor),
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                start: 0,
                end: 0,
                top: 0,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: topBackground,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 11,
                top: 11,
                child: _ChallengeStateIcon(isCompleted: _showCompletedState),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                top: challenge.imageSize == 73 ? 42 : 27,
                child: Center(
                  child: Image.asset(
                    challenge.imageAsset,
                    width: challenge.imageSize,
                    height: challenge.imageSize,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              PositionedDirectional(
                start: 12,
                end: 12,
                top: 162,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 40,
                      child: Text(
                        challenge.title,
                        textAlign: TextAlign.right,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF353A62),
                          fontWeight: FontWeight.w800,
                          height: 1.58,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isClaimed ? 'تم الاستلام' : challenge.status,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF727880),
                        fontSize: 11,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      challenge.rewardLabel,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: width < 175 ? 15 : 18,
                        height: 1.2,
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

class _ChallengeStateIcon extends StatelessWidget {
  const _ChallengeStateIcon({required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: const Color(0xFF12D18E),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 18),
      );
    }
    return const Icon(Icons.lock_rounded, color: AppColors.primary, size: 24);
  }
}

class _RewardChallenge {
  const _RewardChallenge({
    required this.id,
    required this.title,
    required this.status,
    required this.rewardLabel,
    required this.imageAsset,
    required this.imageBackground,
    required this.action,
    this.isCompleted = false,
    this.imageSize = 96,
  });

  final String id;
  final String title;
  final String status;
  final String rewardLabel;
  final String imageAsset;
  final Color imageBackground;
  final _RewardChallengeAction action;
  final bool isCompleted;
  final double imageSize;
}

enum _RewardChallengeAction {
  claimGift,
  profileEdit,
  store,
  discountCard,
  wallet,
  creatorCenter,
  redeem,
}

abstract final class _RewardsAssets {
  static const storeChallenge =
      'assets/images/creator_center/rewards_store_challenge.png';
  static const profileChallenge =
      'assets/images/creator_center/rewards_profile_challenge.png';
  static const creatorBadge =
      'assets/images/creator_center/creator_join_badge.png';
  static const walletCoin =
      'assets/images/creator_center/rewards_wallet_coin.png';
  static const giftSmall =
      'assets/images/creator_center/rewards_gift_small.png';
  static const giftDialog =
      'assets/images/creator_center/rewards_gift_dialog.png';
}
