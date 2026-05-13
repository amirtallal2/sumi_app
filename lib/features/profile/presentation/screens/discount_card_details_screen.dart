import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/data/community_data.dart';
import '../data/profile_data.dart';

abstract final class _DetailsAssets {
  static const close = 'assets/svg/profile/discount1_close.svg';
  static const cardBackground =
      'assets/svg/profile/discount_card_gold_background.svg';
  static const cardLogo =
      'assets/images/profile/discount_card_figma_family.png';
}

class DiscountCardDetailsScreen extends StatefulWidget {
  const DiscountCardDetailsScreen({super.key, required this.args});

  final DiscountCardDetailsArgs args;

  @override
  State<DiscountCardDetailsScreen> createState() =>
      _DiscountCardDetailsScreenState();
}

class _DiscountCardDetailsScreenState extends State<DiscountCardDetailsScreen> {
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _isActive = widget.args.isActive;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        bottomNavigationBar: _DetailsBottomBar(
          isActive: _isActive,
          onRequestNew: () => Navigator.of(context).pushNamed(
            AppRoutes.discountCard,
            arguments: DiscountCardScreenArgs(
              initialCode: widget.args.offerCode,
            ),
          ),
          onToggleStatus: _handleToggleStatus,
        ),
        body: Stack(
          children: [
            Container(
              height: 450,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFD17401), Colors.white],
                  stops: [-0.03, 0.5],
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: _DetailsHeader(
                      onClose: () => Navigator.of(context).maybePop(),
                      onAddCard: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.discountCardActivation),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _DetailsCardPreview(title: widget.args.cardTitle),
                  ),
                  Expanded(
                    child: ValueListenableBuilder<AppProfileSummary>(
                      valueListenable: profileSummaryNotifier,
                      builder: (context, profile, _) {
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(24, 37, 24, 24),
                          children: [
                            _CardInfoPanel(
                              holderName: profile.name,
                              expiresAt: widget.args.expiresAt,
                              cardTitle: widget.args.cardTitle,
                              cardNumber: widget.args.cardNumber,
                              isActive: _isActive,
                            ),
                            const SizedBox(height: 18),
                            _MoreLink(onTap: _showMoreDetails),
                            const SizedBox(height: 20),
                            _TrendVideosSection(onOpenVideo: _openVideo),
                            const SizedBox(height: 20),
                            _CommunityPreviewSection(
                              onOpenCommunity: () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.community),
                              onOpenPost: _openPost,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleToggleStatus() {
    if (!_isActive) {
      Navigator.of(context).pushNamed(AppRoutes.discountCardActivation);
      return;
    }
    setState(() => _isActive = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم إيقاف البطاقة مؤقتاً')));
  }

  void _showMoreDetails() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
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
                      color: const Color(0xFFDFE2EB),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'تفاصيل إضافية',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.title,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                _PlainDetailRow(
                  label: 'كود العرض',
                  value: widget.args.offerCode,
                ),
                const _PlainDetailRow(
                  label: 'طريقة الإصدار',
                  value: 'داخل التطبيق',
                ),
                const _PlainDetailRow(label: 'الشحن', value: 'مجاني'),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openVideo(CommunityVideoEntry entry) {
    Navigator.of(context).pushNamed(
      AppRoutes.communityVideoDetails,
      arguments: CommunityVideoDetailsArgs(entry: entry),
    );
  }

  void _openPost(CommunityPost post) {
    Navigator.of(context).pushNamed(
      AppRoutes.communityPostDetails,
      arguments: CommunityPostDetailsArgs(post: post),
    );
  }
}

class _DetailsHeader extends StatelessWidget {
  const _DetailsHeader({required this.onClose, required this.onAddCard});

  final VoidCallback onClose;
  final VoidCallback onAddCard;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _HeaderButton(
          onTap: onClose,
          child: SvgPicture.asset(_DetailsAssets.close, width: 24, height: 24),
        ),
        const Spacer(),
        InkWell(
          onTap: onAddCard,
          borderRadius: BorderRadius.circular(60),
          child: Container(
            width: 153,
            height: 55,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.26),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Text(
              'أضافة بطاقة',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.39,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(60),
      child: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.24),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _DetailsCardPreview extends StatelessWidget {
  const _DetailsCardPreview({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 209,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              _DetailsAssets.cardBackground,
              fit: BoxFit.fill,
            ),
          ),
          PositionedDirectional(
            end: 30,
            top: 33,
            bottom: 24,
            child: SizedBox(
              width: 205,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.primarySurface,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'يمكنك استخدام البطاقه داخل الفروع',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.border,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                  const Spacer(),
                  Image.asset(
                    _DetailsAssets.cardLogo,
                    width: 55,
                    height: 51,
                    fit: BoxFit.contain,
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

class _CardInfoPanel extends StatelessWidget {
  const _CardInfoPanel({
    required this.holderName,
    required this.expiresAt,
    required this.cardTitle,
    required this.cardNumber,
    required this.isActive,
  });

  final String holderName;
  final String expiresAt;
  final String cardTitle;
  final String cardNumber;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final rows = [
      _InfoRowData(
        label: 'اسم حامل البطاقة',
        value: holderName,
        icon: Icons.person_rounded,
      ),
      _InfoRowData(
        label: 'تاريخ انتهاء البطاقة',
        value: expiresAt,
        icon: Icons.calendar_month_rounded,
        forceLtr: true,
      ),
      _InfoRowData(
        label: 'نوع البطاقة',
        value: cardTitle,
        icon: Icons.verified_rounded,
      ),
      _InfoRowData(
        label: 'رقم البطاقة',
        value: cardNumber,
        icon: Icons.format_size_rounded,
        forceLtr: true,
        letterSpacing: 4,
      ),
      _InfoRowData(
        label: 'حالة البطاقة',
        value: isActive ? 'فعال' : 'متوقف',
        icon: Icons.check_circle_rounded,
        valueColor: isActive ? const Color(0xFF1AB385) : AppColors.accentRed,
        showStatusDot: true,
      ),
    ];

    return Column(
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          _CardInfoRow(data: rows[index]),
          if (index != rows.length - 1)
            const Divider(height: 29, color: AppColors.border),
        ],
      ],
    );
  }
}

class _InfoRowData {
  const _InfoRowData({
    required this.label,
    required this.value,
    required this.icon,
    this.forceLtr = false,
    this.letterSpacing = 0,
    this.valueColor,
    this.showStatusDot = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool forceLtr;
  final double letterSpacing;
  final Color? valueColor;
  final bool showStatusDot;
}

class _CardInfoRow extends StatelessWidget {
  const _CardInfoRow({required this.data});

  final _InfoRowData data;

  @override
  Widget build(BuildContext context) {
    final value = Text(
      data.value,
      textAlign: TextAlign.right,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: data.valueColor ?? AppColors.textMuted,
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.61,
        letterSpacing: data.letterSpacing,
      ),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(data.icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  data.label,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                if (data.showStatusDot)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        data.value,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: data.valueColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          height: 1.61,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: data.valueColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  )
                else if (data.forceLtr)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: value,
                    ),
                  )
                else
                  value,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreLink extends StatelessWidget {
  const _MoreLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(onPressed: onTap, child: const Text('عرض المزيد')),
    );
  }
}

class _TrendVideosSection extends StatelessWidget {
  const _TrendVideosSection({required this.onOpenVideo});

  final ValueChanged<CommunityVideoEntry> onOpenVideo;

  @override
  Widget build(BuildContext context) {
    final videos = [
      communityVideoEntries[2],
      communityVideoEntries[3],
      communityVideoEntries[1],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: '👀 مكتبة فيديوهات الترند الان!',
          onTap: () => onOpenVideo(videos.first),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 116,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            reverse: true,
            itemCount: videos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return _TrendVideoCard(
                entry: videos[index],
                onTap: () => onOpenVideo(videos[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.title,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(onPressed: onTap, child: const Text('عرض المزيد')),
      ],
    );
  }
}

class _TrendVideoCard extends StatelessWidget {
  const _TrendVideoCard({required this.entry, required this.onTap});

  final CommunityVideoEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 246,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(entry.imagePath, fit: BoxFit.cover),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.62),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              end: 12,
              bottom: 12,
              start: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    entry.title,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${entry.views} • ${entry.timeAgo}',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    entry.duration,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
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

class _CommunityPreviewSection extends StatelessWidget {
  const _CommunityPreviewSection({
    required this.onOpenCommunity,
    required this.onOpenPost,
  });

  final VoidCallback onOpenCommunity;
  final ValueChanged<CommunityPost> onOpenPost;

  @override
  Widget build(BuildContext context) {
    final posts = communityProfilePosts.take(2).toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: '🔥 المحتوي الأشهر فى المجتمع',
          onTap: onOpenCommunity,
        ),
        const SizedBox(height: 12),
        ...posts.map(
          (post) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CommunityPostPreview(
              post: post,
              onTap: () => onOpenPost(post),
            ),
          ),
        ),
      ],
    );
  }
}

class _CommunityPostPreview extends StatelessWidget {
  const _CommunityPostPreview({required this.post, required this.onTap});

  final CommunityPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBackground),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSoft,
                  size: 22,
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            post.badge.isEmpty ? 'متابعة' : post.badge,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          post.author == 'أنت' ? 'ياسين الامير' : post.author,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.title,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      post.timeAgo,
                      textAlign: TextAlign.right,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSoft,
                        fontSize: 8,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 18,
                  backgroundImage: AssetImage(post.avatarPath),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              post.content,
              textAlign: TextAlign.right,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF323F49),
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
            if (post.hashTags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: post.hashTags
                    .map((tag) => _HashTagPill(tag: tag))
                    .toList(growable: false),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.cardBackground),
            const SizedBox(height: 12),
            Row(
              children: [
                _PostAction(
                  icon: Icons.favorite_border_rounded,
                  label: 'اعجبني',
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تسجيل الإعجاب')),
                  ),
                ),
                const SizedBox(width: 12),
                _PostAction(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'أضف رد',
                  onTap: onTap,
                ),
                const Spacer(),
                Text(
                  post.commentsSummary,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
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

class _HashTagPill extends StatelessWidget {
  const _HashTagPill({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        tag,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PostAction extends StatelessWidget {
  const _PostAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textMuted, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsBottomBar extends StatelessWidget {
  const _DetailsBottomBar({
    required this.isActive,
    required this.onRequestNew,
    required this.onToggleStatus,
  });

  final bool isActive;
  final VoidCallback onRequestNew;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0D04060F),
            offset: Offset(0, 4),
            blurRadius: 60,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 60,
                child: FilledButton(
                  onPressed: onRequestNew,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('طلب بطاقة جديدة'),
                ),
              ),
            ),
            const SizedBox(width: 22),
            Expanded(
              child: SizedBox(
                height: 60,
                child: FilledButton(
                  onPressed: onToggleStatus,
                  style: FilledButton.styleFrom(
                    backgroundColor: isActive
                        ? const Color(0xFFFADCDF)
                        : AppColors.primarySurface,
                    foregroundColor: isActive
                        ? const Color(0xFFD01B2D)
                        : AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(isActive ? 'إيقاف البطاقة' : 'تفعيل البطاقة'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlainDetailRow extends StatelessWidget {
  const _PlainDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            label,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            value,
            textAlign: TextAlign.left,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
