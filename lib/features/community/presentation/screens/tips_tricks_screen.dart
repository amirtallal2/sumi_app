import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_colors.dart';

class TipsTricksScreen extends StatefulWidget {
  const TipsTricksScreen({super.key});

  @override
  State<TipsTricksScreen> createState() => _TipsTricksScreenState();
}

class _TipsTricksScreenState extends State<TipsTricksScreen> {
  late final TextEditingController _searchController;
  String _selectedCategory = 'الموضة';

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

  List<_BlogArticle> get _visibleArticles {
    final query = _searchController.text.trim();
    final byCategory = _selectedCategory == 'عرض الكل'
        ? _blogArticles
        : _blogArticles
              .where(
                (article) =>
                    article.category == _selectedCategory ||
                    _selectedCategory == 'الأكثر مشاهدة' ||
                    _selectedCategory == 'عرض المزيد',
              )
              .toList(growable: false);

    if (query.isEmpty) {
      return byCategory;
    }

    return byCategory
        .where(
          (article) =>
              article.title.contains(query) ||
              article.description.contains(query) ||
              article.category.contains(query),
        )
        .toList(growable: false);
  }

  void _openArticle(_BlogArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _BlogArticleDetailsScreen(article: article),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              children: [
                _BlogTopBar(onBack: () => Navigator.of(context).maybePop()),
                const SizedBox(height: 14),
                _BlogSearchField(controller: _searchController),
                const SizedBox(height: 14),
                _BlogCategoryStrip(
                  selected: _selectedCategory,
                  onChanged: (category) {
                    setState(() => _selectedCategory = category);
                  },
                ),
                const SizedBox(height: 14),
                if (_visibleArticles.isEmpty)
                  const _BlogEmptyState()
                else
                  ..._visibleArticles.map(
                    (article) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _BlogArticleRow(
                        article: article,
                        onTap: () => _openArticle(article),
                      ),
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

class _BlogArticleDetailsScreen extends StatefulWidget {
  const _BlogArticleDetailsScreen({required this.article});

  final _BlogArticle article;

  @override
  State<_BlogArticleDetailsScreen> createState() =>
      _BlogArticleDetailsScreenState();
}

class _BlogArticleDetailsScreenState extends State<_BlogArticleDetailsScreen> {
  bool _liked = false;

  Future<void> _openShareSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) =>
          _BlogShareSheet(onClose: () => Navigator.of(sheetContext).pop()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          body: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              Image.asset(
                _BlogAssets.hero,
                width: double.infinity,
                height: 340,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      textDirection: TextDirection.ltr,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.of(context).maybePop(),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: SvgPicture.asset(
                              _BlogAssets.arrowDown,
                              width: 20,
                              height: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: _BlogArticleTitleBlock()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _BlogBodyText(),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        _BlogAssets.articleImage,
                        height: 297,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _BlogRelatedArticles(onOpen: (_) => _openShareSheet()),
                    const SizedBox(height: 24),
                    const Divider(color: Color(0xFFEEEEEE), height: 1),
                    const SizedBox(height: 18),
                    _BlogArticleActions(
                      liked: _liked,
                      onShare: _openShareSheet,
                      onLike: () => setState(() => _liked = !_liked),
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

class _BlogTopBar extends StatelessWidget {
  const _BlogTopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(
          child: Text(
            'المدونة',
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
              fontSize: 20,
              height: 1.25,
            ),
          ),
        ),
        const SizedBox(width: 18),
        _BlogCircleButton(asset: _BlogAssets.arrowRight, onTap: onBack),
      ],
    );
  }
}

class _BlogCircleButton extends StatelessWidget {
  const _BlogCircleButton({required this.asset, required this.onTap});

  final String asset;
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
          child: Center(child: SvgPicture.asset(asset, width: 24, height: 24)),
        ),
      ),
    );
  }
}

class _BlogSearchField extends StatelessWidget {
  const _BlogSearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.title,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'ابحث عن المقالات',
          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFFCED7DE),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(14),
            child: SvgPicture.asset(_BlogAssets.search, width: 20, height: 20),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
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
        ),
      ),
    );
  }
}

class _BlogCategoryStrip extends StatelessWidget {
  const _BlogCategoryStrip({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _blogCategories
            .map(
              (category) => Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: _BlogCategoryChip(
                  label: category,
                  selected: selected == category,
                  onTap: () => onChanged(category),
                ),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

class _BlogCategoryChip extends StatelessWidget {
  const _BlogCategoryChip({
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
      borderRadius: BorderRadius.circular(46),
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(46),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: selected ? AppColors.primary : const Color(0xFF7991A4),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.39,
          ),
        ),
      ),
    );
  }
}

class _BlogArticleRow extends StatelessWidget {
  const _BlogArticleRow({required this.article, required this.onTap});

  final _BlogArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  article.title,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  article.description,
                  textAlign: TextAlign.right,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF7991A4),
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                    height: 1.67,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'عرض المقالة',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                    height: 1.39,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              article.imagePath,
              width: 160,
              height: 119,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlogArticleTitleBlock extends StatelessWidget {
  const _BlogArticleTitleBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _blogFeatureTitle,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
            fontSize: 24,
            height: 1.51,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'الموضة والجمال  •  منذ يوم واحد  •  7.6 مليون مشاهدة',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w600,
            fontSize: 11,
            height: 1.3,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _BlogBodyText extends StatelessWidget {
  const _BlogBodyText();

  @override
  Widget build(BuildContext context) {
    return Text(
      _blogArticleBody,
      textAlign: TextAlign.right,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppColors.title,
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 1.72,
      ),
    );
  }
}

class _BlogRelatedArticles extends StatelessWidget {
  const _BlogRelatedArticles({required this.onOpen});

  final ValueChanged<_BlogArticle> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'مقالات مشابهة',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _relatedArticles
                .map(
                  (article) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 16),
                    child: _RelatedArticleCard(
                      article: article,
                      onTap: () => onOpen(article),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ),
      ],
    );
  }
}

class _RelatedArticleCard extends StatelessWidget {
  const _RelatedArticleCard({required this.article, required this.onTap});

  final _BlogArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 160,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                article.imagePath,
                height: 90,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              article.title,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'عرض المقالة',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 10,
                height: 1.39,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlogArticleActions extends StatelessWidget {
  const _BlogArticleActions({
    required this.liked,
    required this.onShare,
    required this.onLike,
  });

  final bool liked;
  final VoidCallback onShare;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _BlogFooterAction(
            asset: _BlogAssets.share,
            label: 'مشاركة',
            subLabel: '',
            onTap: onShare,
          ),
        ),
        Expanded(
          child: _BlogFooterAction(
            asset: _BlogAssets.like,
            label: '20 ألف أعجاب',
            color: liked ? AppColors.primary : null,
            onTap: onLike,
          ),
        ),
      ],
    );
  }
}

class _BlogFooterAction extends StatelessWidget {
  const _BlogFooterAction({
    required this.asset,
    required this.label,
    required this.onTap,
    this.subLabel,
    this.color,
  });

  final String asset;
  final String label;
  final String? subLabel;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Column(
        children: [
          SvgPicture.asset(
            asset,
            width: 28,
            height: 28,
            colorFilter: color == null
                ? null
                : ColorFilter.mode(color!, BlendMode.srcIn),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color ?? const Color(0xFFAAB9C5),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlogShareSheet extends StatelessWidget {
  const _BlogShareSheet({required this.onClose});

  final VoidCallback onClose;

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(
      const ClipboardData(text: 'https://sumi.app/community/blog/article'),
    );
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Container(
          height: 444,
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 36),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 3,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onClose,
                    child: SvgPicture.asset(
                      _BlogAssets.close,
                      width: 24,
                      height: 24,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'مشاركة المقالة',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.title,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                ],
              ),
              const SizedBox(height: 22),
              const _ShareSectionTitle(title: 'الاصدقاء'),
              const SizedBox(height: 16),
              _SharePeopleRow(people: _sharePeople),
              const SizedBox(height: 24),
              const _ShareSectionTitle(title: 'وسائل التواصل الاجتماعي'),
              const SizedBox(height: 16),
              _ShareSocialRow(onCopy: () => _copyLink(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareSectionTitle extends StatelessWidget {
  const _ShareSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: const Color(0xFFEEEEEE))),
        const SizedBox(width: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: const Color(0xFFB6C3CD),
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _SharePeopleRow extends StatelessWidget {
  const _SharePeopleRow({required this.people});

  final List<_SharePerson> people;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: people
            .map(
              (person) => Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: SizedBox(
                  width: 60,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          person.imagePath,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        person.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.title,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}

class _ShareSocialRow extends StatelessWidget {
  const _ShareSocialRow({required this.onCopy});

  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _ShareSocialItem(
            label: 'نسخ الرابط',
            color: const Color(0xFFEDE7F6),
            asset: _BlogAssets.copy,
            isSvg: true,
            onTap: onCopy,
          ),
          const SizedBox(width: 12),
          ..._shareSocialItems.map(
            (item) => Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: _ShareSocialItem(
                label: item.label,
                color: item.color,
                asset: item.asset,
                isSvg: item.isSvg,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareSocialItem extends StatelessWidget {
  const _ShareSocialItem({
    required this.label,
    required this.color,
    required this.asset,
    required this.isSvg,
    required this.onTap,
  });

  final String label;
  final Color color;
  final String asset;
  final bool isSvg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Center(
                child: isSvg
                    ? SvgPicture.asset(asset, width: 28, height: 28)
                    : Image.asset(asset, width: 28, height: 28),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlogEmptyState extends StatelessWidget {
  const _BlogEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'لا توجد مقالات مطابقة للبحث الآن.',
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: const Color(0xFF7991A4),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _BlogArticle {
  const _BlogArticle({
    required this.title,
    required this.description,
    required this.category,
    required this.imagePath,
  });

  final String title;
  final String description;
  final String category;
  final String imagePath;
}

class _SharePerson {
  const _SharePerson({required this.name, required this.imagePath});

  final String name;
  final String imagePath;
}

class _ShareSocial {
  const _ShareSocial({
    required this.label,
    required this.color,
    required this.asset,
    required this.isSvg,
  });

  final String label;
  final Color color;
  final String asset;
  final bool isSvg;
}

abstract final class _BlogAssets {
  static const hero = 'assets/images/community/blog_hero.png';
  static const articleImage = 'assets/images/community/blog_article_image.png';
  static const list1 = 'assets/images/community/blog_list_1.png';
  static const list2 = 'assets/images/community/blog_list_2.png';
  static const list3 = 'assets/images/community/blog_list_3.png';
  static const list4 = 'assets/images/community/blog_list_4.png';
  static const list5 = 'assets/images/community/blog_list_5.png';
  static const related1 = 'assets/images/community/blog_related_1.png';
  static const related2 = 'assets/images/community/blog_related_2.png';
  static const related3 = 'assets/images/community/blog_related_3.png';
  static const friend2 = 'assets/images/community/blog_friend_2.png';
  static const friend3 = 'assets/images/community/blog_friend_3.png';
  static const friend4 = 'assets/images/community/blog_friend_4.png';
  static const friend5 = 'assets/images/community/blog_friend_5.png';
  static const socialWechat =
      'assets/images/community/blog_social_icon_wechat.png';
  static const socialChat = 'assets/images/community/blog_social_icon_chat.png';
  static const socialYahoo =
      'assets/images/community/blog_social_icon_yahoo.png';
  static const arrowRight = 'assets/svg/community/blog_arrow_sm_right.svg';
  static const arrowDown = 'assets/svg/community/blog_arrow_down.svg';
  static const search = 'assets/svg/community/blog_search.svg';
  static const share = 'assets/svg/community/blog_share.svg';
  static const like = 'assets/svg/community/blog_like.svg';
  static const close = 'assets/svg/community/blog_close.svg';
  static const copy = 'assets/svg/community/blog_copy.svg';
}

const _blogFeatureTitle = 'اصنعي ديكور بيتك بنفسك بسهولة!';

const _blogArticleBody = '''
التأثير الثقافي على صناعة الموضة
التبادل الثقافي: يُساهم التبادل الثقافي في نشر أنماط الموضة و الأساليب المُختلفة في العالم، و ذلك من خلال السفر و التجارة و وسائل التواصل الحديثة.
العولمة: تُساهم العولمة في دمج أنماط الموضة المُختلفة في العالم، و ذلك من خلال التبادل الثقافي و تطور صناعة الأزياء.
الابتكار: تُساهم الثقافات المُختلفة في إلهام مُصممي الأزياء و إدخال الابتكارات و الأساليب الجديدة في صناعة الأزياء.

التأثير الاجتماعي على عالم الأزياء والموضة
لا يقتصر عالم الأزياء والموضة على اختيار الملابس و الأكسسوارات فحسب، بل هو عالم يتأثر بِالشكل الاجتماعي، ويؤثر عليه في الوقت نفسه، فالموضة تعكس الظروف الاجتماعية والتغيرات التي تطرأ على المجتمع، وفي الوقت نفسه تساهم في تغيير النظرات والمعتقدات الاجتماعية.

التأثير الاقتصادي لِصناعة الأزياء
الصناعة: تُعد صناعة الأزياء مجالًا واسعًا لإنتاج العديد من المنتجات، مثل الملابس و الأكسسوارات و الأحذية و المجوهرات، وتشمل هذه الصناعة مختلف الأنشطة مثل التصميم والخياطة والتغليف والتوزيع.
''';

const _blogCategories = <String>[
  'عرض المزيد',
  'المطبخ',
  'الموضة',
  'الأكثر مشاهدة',
  'عرض الكل',
];

const _articleDescription =
    'تُستخدم المواد الطبيعية و التقنيات التقليدية في صناعة الأزياء في مُجتمعات مُختلفة، وذلك لتعكس البيئة والثقافة التي تعيش فيها..';

const _blogArticles = <_BlogArticle>[
  _BlogArticle(
    title: 'ملابس الصيف الجديدة',
    description: _articleDescription,
    category: 'الموضة',
    imagePath: _BlogAssets.list1,
  ),
  _BlogArticle(
    title: 'قمصان بألوان زاهية',
    description: _articleDescription,
    category: 'الموضة',
    imagePath: _BlogAssets.list2,
  ),
  _BlogArticle(
    title: 'تصاميم فساتين سهرة',
    description: _articleDescription,
    category: 'الموضة',
    imagePath: _BlogAssets.list3,
  ),
  _BlogArticle(
    title: 'مجموعات ملابس رياضية',
    description: _articleDescription,
    category: 'الأكثر مشاهدة',
    imagePath: _BlogAssets.list4,
  ),
  _BlogArticle(
    title: 'فساتين زفاف مبتكرة',
    description: _articleDescription,
    category: 'المطبخ',
    imagePath: _BlogAssets.list5,
  ),
];

const _relatedArticles = <_BlogArticle>[
  _BlogArticle(
    title: 'عنوان الفيديو المعروض هنا',
    description: '2 مليون • منذ يوم واحد',
    category: 'الأكثر مشاهدة',
    imagePath: _BlogAssets.related1,
  ),
  _BlogArticle(
    title: 'فساتين زفاف مبتكرة',
    description: '2 مليون • منذ يوم واحد',
    category: 'الموضة',
    imagePath: _BlogAssets.related2,
  ),
  _BlogArticle(
    title: 'ملابس الصيف الجديدة',
    description: '2 مليون • منذ يوم واحد',
    category: 'الموضة',
    imagePath: _BlogAssets.related3,
  ),
];

const _sharePeople = <_SharePerson>[
  _SharePerson(name: 'صابر النجار', imagePath: _BlogAssets.friend3),
  _SharePerson(name: 'محمود عبدالله', imagePath: _BlogAssets.friend4),
  _SharePerson(name: 'عمر الكيلانى', imagePath: _BlogAssets.friend5),
  _SharePerson(name: 'يوسف خميس', imagePath: _BlogAssets.friend2),
];

const _shareSocialItems = <_ShareSocial>[
  _ShareSocial(
    label: 'WeChat',
    color: Color(0xFFE7F8EC),
    asset: _BlogAssets.socialWechat,
    isSvg: false,
  ),
  _ShareSocial(
    label: 'Chat',
    color: Color(0xFFEAF2FF),
    asset: _BlogAssets.socialChat,
    isSvg: false,
  ),
  _ShareSocial(
    label: 'Yahoo',
    color: Color(0xFFF1E8FF),
    asset: _BlogAssets.socialYahoo,
    isSvg: false,
  ),
  _ShareSocial(
    label: 'واتساب',
    color: Color(0xFFE7F8EC),
    asset: _BlogAssets.socialWechat,
    isSvg: false,
  ),
  _ShareSocial(
    label: 'تلجرام',
    color: Color(0xFFEAF2FF),
    asset: _BlogAssets.socialChat,
    isSvg: false,
  ),
];
