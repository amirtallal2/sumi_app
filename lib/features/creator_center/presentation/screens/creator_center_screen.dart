import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/creator_center_data.dart';

abstract final class _CreatorCenterAssets {
  static const introReels =
      'assets/images/creator_center/creator_intro_reels.png';
  static const introBadge =
      'assets/images/creator_center/creator_intro_badge.png';
  static const infoThumbOne =
      'assets/images/creator_center/creator_info_thumb_1.png';
  static const infoThumbTwo =
      'assets/images/creator_center/creator_info_thumb_2.png';
  static const benefitsWrap =
      'assets/images/creator_center/creator_benefits_wrap.png';
  static const joinBadge =
      'assets/images/creator_center/creator_join_badge.png';
}

class CreatorCenterScreen extends StatelessWidget {
  const CreatorCenterScreen({
    super.key,
    this.highlightedSection = CreatorCenterSection.account,
  });

  final CreatorCenterSection highlightedSection;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return _CreatorFrame(
      overlayStyle: SystemUiOverlayStyle.light,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = math.max(constraints.maxHeight, 932.0);
          return SingleChildScrollView(
            child: Container(
              height: height,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [-0.03, 0.5],
                  colors: [AppColors.primary, Colors.white],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    8,
                    24,
                    MediaQuery.paddingOf(context).bottom + 52,
                  ),
                  child: Column(
                    children: [
                      _CreatorTopBar(
                        title: 'مركز المبدعين سومي',
                        onBack: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(height: 32),
                      const _CreatorIntroMedia(),
                      const SizedBox(height: 32),
                      Text(
                        'أكسب المال من خلال إبداعك!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.title,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                      ),
                      const SizedBox(height: 17),
                      Text(
                        'تعاون مع العلامات التجارية بسهولة واكسب المال عندما تشارك محتوي للحملات ..',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.title,
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _CreatorIntroLinks(
                        onBenefitsTap: () =>
                            _open(context, const _CreatorBenefitsScreen()),
                        onInfoTap: () =>
                            _open(context, const _CreatorInfoScreen()),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () =>
                            _open(context, const _CreatorJoinScreen()),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(60),
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('التحقق والانضمام'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CreatorFrame extends StatelessWidget {
  const _CreatorFrame({
    required this.child,
    this.overlayStyle = SystemUiOverlayStyle.dark,
  });

  final Widget child;
  final SystemUiOverlayStyle overlayStyle;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle.copyWith(statusBarColor: Colors.transparent),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(backgroundColor: Colors.white, body: child),
      ),
    );
  }
}

class _CreatorTopBar extends StatelessWidget {
  const _CreatorTopBar({
    this.title,
    required this.onBack,
    this.showMore = true,
  });

  final String? title;
  final VoidCallback onBack;
  final bool showMore;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 55,
      child: Row(
        children: [
          _CreatorRoundButton(icon: Icons.arrow_forward_rounded, onTap: onBack),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Text(
                    title!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          showMore
              ? const _CreatorRoundButton(icon: Icons.more_horiz_rounded)
              : const SizedBox(width: 55),
        ],
      ),
    );
  }
}

class _CreatorRoundButton extends StatelessWidget {
  const _CreatorRoundButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFC08CE6),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 55,
          height: 55,
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

class _CreatorIntroMedia extends StatelessWidget {
  const _CreatorIntroMedia();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 397,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: -20,
            top: 76,
            child: Transform.rotate(
              angle: -0.08,
              child: Opacity(
                opacity: 0.56,
                child: _CreatorGhostReel(color: const Color(0xFFE9E9E9)),
              ),
            ),
          ),
          Positioned(
            right: -20,
            top: 71,
            child: Transform.rotate(
              angle: 0.14,
              child: Opacity(
                opacity: 0.56,
                child: _CreatorGhostReel(color: const Color(0xFFBCBCBC)),
              ),
            ),
          ),
          Positioned(
            top: 0,
            child: SizedBox(
              width: 305,
              height: 397,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 26,
                    top: 0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset(
                        _CreatorCenterAssets.introReels,
                        width: 252,
                        height: 397,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 107,
                    child: Column(
                      children: [
                        _CreatorFloatingIcon(
                          icon: Icons.favorite_border_rounded,
                        ),
                        const SizedBox(height: 14),
                        _CreatorFloatingIcon(
                          icon: Icons.chat_bubble_outline_rounded,
                        ),
                        const SizedBox(height: 14),
                        _CreatorFloatingIcon(icon: Icons.send_outlined),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    bottom: 111,
                    child: Image.asset(
                      _CreatorCenterAssets.introBadge,
                      width: 41,
                      height: 40,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    left: 44,
                    bottom: 46,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 124,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 211,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ],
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

class _CreatorGhostReel extends StatelessWidget {
  const _CreatorGhostReel({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 173,
      height: 273,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 62,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 113,
                height: 13,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreatorFloatingIcon extends StatelessWidget {
  const _CreatorFloatingIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 24),
    );
  }
}

class _CreatorIntroLinks extends StatelessWidget {
  const _CreatorIntroLinks({
    required this.onBenefitsTap,
    required this.onInfoTap,
  });

  final VoidCallback onBenefitsTap;
  final VoidCallback onInfoTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _CreatorInlineLink(
          label: 'المزايا',
          icon: Icons.verified_outlined,
          onTap: onBenefitsTap,
        ),
        const SizedBox(width: 30),
        _CreatorInlineLink(
          label: 'التعرف علي الخدمة',
          icon: Icons.info_outline_rounded,
          onTap: onInfoTap,
        ),
      ],
    );
  }
}

class _CreatorInlineLink extends StatelessWidget {
  const _CreatorInlineLink({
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
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 8),
            Text(
              label,
              textDirection: TextDirection.rtl,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatorInfoScreen extends StatelessWidget {
  const _CreatorInfoScreen();

  @override
  Widget build(BuildContext context) {
    return _CreatorFrame(
      overlayStyle: SystemUiOverlayStyle.light,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [-0.03, 0.5],
                  colors: [AppColors.primary, Colors.white],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    8,
                    24,
                    MediaQuery.paddingOf(context).bottom + 36,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CreatorTopBar(
                        onBack: () => Navigator.of(context).maybePop(),
                        showMore: false,
                      ),
                      const SizedBox(height: 12),
                      const _CreatorTiltedCard(),
                      const SizedBox(height: 28),
                      const _CreatorTextBlock(
                        body:
                            'إذا كنت مبدعًا طموحًا وتسعى للتعاون مع العلامات التجارية، فإن مركز مبدعي سومي هو الوجهة المثالية لك. اكتشف كيف يعمل مركز المبدعين، وتعرّف على الآليات التي يوفّرها لتعزيز شراكاتك والاستفادة القصوى من فرص التعاون مع العلامات التجارية.',
                      ),
                      const SizedBox(height: 18),
                      const _CreatorTextBlock(
                        title: 'ما المقصود بمركز المبدعين؟',
                        body:
                            'مركز المبدعين هو المنصة الرسمية للتواصل والتعاون بين العلامات التجارية وصنّاع المحتوى والمبدعين على سومي. من خلال مركز المبدعين، يمكنك الانضمام إلى حملات مدفوعة أو قائمة على المكافآت، مما يتيح لك فرصة فريدة للتعاون مع العلامات التجارية وتوسيع تأثيرك الإبداعي ..',
                      ),
                      const SizedBox(height: 28),
                      const _CreatorTextBlock(
                        title: 'ما فوائد الانضمام ؟',
                        body:
                            'عند انضمامك إلى مركز المبدعين، ستتاح لك فرص مميزة للتواصل مع العلامات التجارية والحصول على رعايات حصرية. بالإضافة إلى ذلك، ستحظى بدعم رسمي من منصة سومي فيما يتعلق بحملات العلامات التجارية، مع إمكانية الوصول إلى صلاحيات تتيح لك التعاون عبر الإنترنت بسهولة وفعالية، مما يعزز من تأثيرك وإبداعك.',
                      ),
                      const SizedBox(height: 28),
                      const _CreatorTextBlock(
                        title:
                            'كيف يكون التعاون مع العلامات التجارية في سومي ؟',
                        body:
                            'دليل شامل يوضح كيفية بناء شراكات ناجحة بين المبدعين والعلامات التجارية عبر مركز المبدعين في سومي، وأهم الآليات التي تجعل التعاون مثمرًا وسهلًا للطرفين.',
                        titleSize: 23,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CreatorTiltedCard extends StatelessWidget {
  const _CreatorTiltedCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 184,
      child: Center(
        child: Transform.rotate(
          angle: -0.065,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -6,
                top: 48,
                child: Transform.rotate(
                  angle: -0.005,
                  child: Container(
                    width: 264,
                    height: 118,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
              Transform.rotate(
                angle: 0.074,
                child: Container(
                  width: 294,
                  height: 144,
                  padding: const EdgeInsets.fromLTRB(18, 13, 22, 18),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(36),
                  ),
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: Text(
                          'مركز المبدعين سومي',
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 35,
                                fontWeight: FontWeight.w800,
                                height: 1.06,
                              ),
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        bottom: 0,
                        child: _CreatorAvatarCluster(),
                      ),
                    ],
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

class _CreatorAvatarCluster extends StatelessWidget {
  const _CreatorAvatarCluster();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 44,
      child: Stack(
        children: [
          _CreatorAvatarBubble(
            left: 0,
            top: 0,
            asset: _CreatorCenterAssets.infoThumbOne,
            width: 54,
            height: 81,
            offset: const Offset(-11, -14),
          ),
          _CreatorAvatarBubble(
            left: 27,
            top: 2,
            asset: _CreatorCenterAssets.infoThumbTwo,
            width: 46,
            height: 62,
            offset: const Offset(-1, -11),
          ),
          Positioned(
            left: 54,
            top: 4,
            child: ClipOval(
              child: BackdropFilter(
                filter: ColorFilter.mode(
                  Colors.white.withValues(alpha: 0.31),
                  BlendMode.srcOver,
                ),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.31),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: const Text(
                    '99',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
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

class _CreatorAvatarBubble extends StatelessWidget {
  const _CreatorAvatarBubble({
    required this.left,
    required this.top,
    required this.asset,
    required this.width,
    required this.height,
    required this.offset,
  });

  final double left;
  final double top;
  final String asset;
  final double width;
  final double height;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Transform.translate(
          offset: offset,
          child: Image.asset(asset, width: width, height: height),
        ),
      ),
    );
  }
}

class _CreatorTextBlock extends StatelessWidget {
  const _CreatorTextBlock({
    this.title,
    required this.body,
    this.titleSize = 24,
  });

  final String? title;
  final String body;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.title,
              fontSize: titleSize,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          body,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: const Color(0xFF4A5E6D),
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _CreatorBenefitsScreen extends StatelessWidget {
  const _CreatorBenefitsScreen();

  @override
  Widget build(BuildContext context) {
    return _CreatorFrame(
      overlayStyle: SystemUiOverlayStyle.light,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.13, 0.56],
                  colors: [AppColors.primary, Colors.white],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    8,
                    24,
                    MediaQuery.paddingOf(context).bottom + 40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          _CreatorRoundButton(
                            icon: Icons.arrow_forward_rounded,
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                          const Spacer(),
                        ],
                      ),
                      SizedBox(
                        height: 300,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: -56,
                              top: -70,
                              child: Transform.rotate(
                                angle: 0.19,
                                child: Image.asset(
                                  _CreatorCenterAssets.benefitsWrap,
                                  width: 267,
                                  height: 267,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 8,
                              bottom: 0,
                              child: SizedBox(
                                width: 376,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'المزايا',
                                      textAlign: TextAlign.right,
                                      style: Theme.of(context)
                                          .textTheme
                                          .displaySmall
                                          ?.copyWith(
                                            color: AppColors.primary,
                                            fontSize: 48,
                                            fontWeight: FontWeight.w800,
                                            height: 1.05,
                                          ),
                                    ),
                                    Text(
                                      'افتح المزايا التى تساعدك على النمو كمبدع',
                                      textAlign: TextAlign.right,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.primary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            height: 1.5,
                                          ),
                                    ),
                                    const SizedBox(height: 18),
                                    const _CreatorLevelProgress(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const _CreatorRequirementTitle(
                        'أكثر من 1000 الف متابع من المتابعين.',
                      ),
                      const SizedBox(height: 8),
                      const _CreatorBenefitRow(
                        items: [
                          _CreatorBenefitItem('الأرباح من المستخدمين', true),
                          _CreatorBenefitItem('الأرباح من التجار', false),
                        ],
                      ),
                      const SizedBox(height: 36),
                      const _CreatorRequirementTitle(
                        'أكثر من 10000 الف متابع من المتابعين.',
                      ),
                      const SizedBox(height: 8),
                      const _CreatorBenefitRow(
                        items: [
                          _CreatorBenefitItem('الأرباح من المستخدمين', false),
                          _CreatorBenefitItem('الأرباح من المشاهدات', false),
                        ],
                      ),
                      const SizedBox(height: 36),
                      const _CreatorRequirementTitle(
                        'أكثر من 10000 الف متابع من المتابعين.',
                      ),
                      const SizedBox(height: 8),
                      const _CreatorBenefitRow(
                        items: [
                          _CreatorBenefitItem('الأرباح من المستخدمين', false),
                          _CreatorBenefitItem('دعم مباشر', false),
                        ],
                      ),
                      const SizedBox(height: 36),
                      const _CreatorBenefitCard(
                        text: 'ميزات إضافية للمشاريع المعقدة.',
                        unlocked: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CreatorLevelProgress extends StatelessWidget {
  const _CreatorLevelProgress();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: const [
            Expanded(flex: 54, child: _CreatorProgressSegment(active: true)),
            SizedBox(width: 3),
            Expanded(flex: 69, child: _CreatorProgressSegment(active: false)),
            SizedBox(width: 3),
            Expanded(flex: 104, child: _CreatorProgressSegment(active: false)),
            SizedBox(width: 3),
            Expanded(flex: 140, child: _CreatorProgressSegment(active: false)),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            _progressLabel(context, '100', true),
            _progressLabel(context, '10k', false),
            _progressLabel(context, '100k', false),
            _progressLabel(context, '500k', false),
          ],
        ),
      ],
    );
  }

  Widget _progressLabel(BuildContext context, String label, bool active) {
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: active ? AppColors.primary : const Color(0xFFEBD9FB),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 2.5,
        ),
      ),
    );
  }
}

class _CreatorProgressSegment extends StatelessWidget {
  const _CreatorProgressSegment({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      color: active ? AppColors.primary : const Color(0xFFEBD9FB),
    );
  }
}

class _CreatorRequirementTitle extends StatelessWidget {
  const _CreatorRequirementTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.right,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: AppColors.title,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _CreatorBenefitItem {
  const _CreatorBenefitItem(this.text, this.unlocked);

  final String text;
  final bool unlocked;
}

class _CreatorBenefitRow extends StatelessWidget {
  const _CreatorBenefitRow({required this.items});

  final List<_CreatorBenefitItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(
            flex: i == 0 ? 209 : 165,
            child: _CreatorBenefitCard(
              text: items[i].text,
              unlocked: items[i].unlocked,
            ),
          ),
          if (i != items.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _CreatorBenefitCard extends StatelessWidget {
  const _CreatorBenefitCard({required this.text, required this.unlocked});

  final String text;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked ? AppColors.primarySurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked ? AppColors.primary : const Color(0xFFF8F8F8),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: unlocked
                  ? const Color(0xFFEBD9FB)
                  : const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              unlocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              text,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.title,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 2.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreatorJoinScreen extends StatefulWidget {
  const _CreatorJoinScreen();

  @override
  State<_CreatorJoinScreen> createState() => _CreatorJoinScreenState();
}

class _CreatorJoinScreenState extends State<_CreatorJoinScreen> {
  final _instagramController = TextEditingController();
  final _snapchatController = TextEditingController();
  final _videoController = TextEditingController();

  @override
  void dispose() {
    _instagramController.dispose();
    _snapchatController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  void _submit() {
    final hasAnyLink =
        _instagramController.text.trim().isNotEmpty ||
        _snapchatController.text.trim().isNotEmpty ||
        _videoController.text.trim().isNotEmpty;
    if (!hasAnyLink) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف رابط حساب واحد على الأقل')),
      );
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم إرسال طلب الانضمام')));
    Navigator.of(context).pushNamed(
      AppRoutes.creatorAccount,
      arguments: const CreatorAccountScreenArgs(
        highlightedSection: CreatorCenterSection.account,
        sourceLabel: 'طلب الانضمام',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _CreatorFrame(
      overlayStyle: SystemUiOverlayStyle.light,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [-0.03, 0.5],
                  colors: [AppColors.primary, Colors.white],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    8,
                    24,
                    MediaQuery.paddingOf(context).bottom + 40,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CreatorTopBar(
                        title: 'مركز المبدعين سومي',
                        onBack: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: Transform.rotate(
                          angle: -0.04,
                          child: SizedBox(
                            width: 138,
                            height: 116,
                            child: Stack(
                              children: [
                                Positioned(
                                  right: 0,
                                  top: 4,
                                  child: Container(
                                    width: 114,
                                    height: 113,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primarySurface,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: AppColors.primary,
                                      size: 48,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 1,
                                  top: 38,
                                  child: Image.asset(
                                    _CreatorCenterAssets.joinBadge,
                                    width: 58,
                                    height: 56,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      Text(
                        'الانضمام الى مركز المبدعين',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.title,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                      ),
                      const SizedBox(height: 17),
                      Text(
                        'للانضمام الى مركز المبدعين سومي يجب عليك :',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.title,
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _CreatorRequirement(
                        'يجب ان يكون عمرك 18 سنة على الاقل',
                      ),
                      const _CreatorRequirement(
                        'لديك 5000 لاف متابعين حقيقيين على حساباتك او اكثر',
                      ),
                      const _CreatorRequirement(
                        'التأكد من أن محتواك هادف ويتبع أرشادات المجتمع وسياسة المحتوي المرتبط بالعلامة التجارية',
                      ),
                      const SizedBox(height: 19),
                      _CreatorSocialField(
                        controller: _instagramController,
                        hint: 'رابط حسابك انستجرام',
                        icon: Icons.camera_alt_outlined,
                      ),
                      const SizedBox(height: 12),
                      _CreatorSocialField(
                        controller: _snapchatController,
                        hint: 'رابط حسابك سناب شات',
                        icon: Icons.chat_bubble_outline_rounded,
                      ),
                      const SizedBox(height: 12),
                      _CreatorSocialField(
                        controller: _videoController,
                        hint: 'رابط حسابك يوتيوب او تيك توك',
                        icon: Icons.play_circle_outline_rounded,
                      ),
                      const SizedBox(height: 19),
                      Text(
                        'بالتسجيل فانك توافق على شروط واحكام منشئ المحتوي وتقر بأنك قد قرأت سياسة الخصوصية ..',
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF7991A4),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(60),
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('الانضمام'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CreatorRequirement extends StatelessWidget {
  const _CreatorRequirement(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.title,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
      ),
    );
  }
}

class _CreatorSocialField extends StatelessWidget {
  const _CreatorSocialField({
    required this.controller,
    required this.hint,
    required this.icon,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        hintText: hint,
        hintTextDirection: TextDirection.rtl,
        prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}
