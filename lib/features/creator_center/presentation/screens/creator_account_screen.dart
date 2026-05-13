import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/data/community_data.dart';
import '../../../profile/presentation/data/profile_data.dart';
import '../data/creator_center_data.dart';

class CreatorAccountScreen extends StatefulWidget {
  const CreatorAccountScreen({
    super.key,
    this.highlightedSection = CreatorCenterSection.account,
    this.sourceLabel,
  });

  final CreatorCenterSection highlightedSection;
  final String? sourceLabel;

  @override
  State<CreatorAccountScreen> createState() => _CreatorAccountScreenState();
}

class _CreatorAccountScreenState extends State<CreatorAccountScreen> {
  late _CreatorDashboardTab _selectedTab;
  late final List<_CreatorServiceEntry> _services;
  late final List<String> _terms;
  final List<_CreatorOrderEntry> _orders = const <_CreatorOrderEntry>[
    _CreatorOrderEntry(number: '#2451', value: '160 ر.س', status: 'متكمل'),
    _CreatorOrderEntry(number: '#2450', value: '160 ر.س', status: 'معلق'),
    _CreatorOrderEntry(number: '#2449', value: '160 ر.س', status: 'مرفوض'),
    _CreatorOrderEntry(number: '#2448', value: '160 ر.س', status: 'متكمل'),
    _CreatorOrderEntry(number: '#2447', value: '160 ر.س', status: 'معلق'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = switch (widget.highlightedSection) {
      CreatorCenterSection.points ||
      CreatorCenterSection.share ||
      CreatorCenterSection.publicProfile ||
      CreatorCenterSection.videoLibrary ||
      CreatorCenterSection.reels => _CreatorDashboardTab.services,
      CreatorCenterSection.account ||
      CreatorCenterSection.tips => _CreatorDashboardTab.orders,
    };
    _services = <_CreatorServiceEntry>[
      _CreatorServiceEntry(
        title: 'اكس بوست صورة (عدد : 1 )',
        price: '2300 ر.س',
        icon: Icons.image_outlined,
      ),
      _CreatorServiceEntry(
        title: 'سناب شات ستوري (عدد : 1 )',
        price: '2300 ر.س',
        icon: Icons.bolt_outlined,
      ),
      _CreatorServiceEntry(
        title: 'فيسبوك بوست (عدد : 1 )',
        price: '2300 ر.س',
        icon: Icons.facebook_rounded,
      ),
      _CreatorServiceEntry(
        title: 'اكس بوست فيديو (عدد : 1 )',
        price: '2300 ر.س',
        icon: Icons.play_circle_outline_rounded,
      ),
      _CreatorServiceEntry(
        title: 'انستقرام ستوري (عدد : 1 )',
        price: '2300 ر.س',
        icon: Icons.camera_alt_outlined,
      ),
      _CreatorServiceEntry(
        title: 'يوتيوب بوست (عدد : 1 )',
        price: '2300 ر.س',
        icon: Icons.smart_display_outlined,
      ),
    ];
    _terms = <String>[
      'مركز المبدعين هو المنصة الرسمية للتواصل والتعاون بين العلامات التجارية وصنّاع المحتوى والمبدعين على سومي. من خلال مركز المبدعين، يمكنك الانضمام إلى حملات مدفوعة أو قائمة على المكافآت، مما يتيح لك فرصة فريدة للتعاون مع العلامات التجارية وتوسيع تأثيرك الإبداعي ..',
      'مركز المبدعين هو المنصة الرسمية للتواصل والتعاون بين العلامات التجارية وصنّاع المحتوى والمبدعين على سومي. من خلال مركز المبدعين، يمكنك الانضمام إلى حملات مدفوعة أو قائمة على المكافآت، مما يتيح لك فرصة فريدة للتعاون مع العلامات التجارية وتوسيع تأثيرك الإبداعي ..',
    ];
  }

  void _openWallet() {
    Navigator.of(context).pushNamed(
      AppRoutes.wallet,
      arguments: const WalletScreenArgs(initialFilter: 'الكل'),
    );
  }

  void _openCreatorProfile() {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.communityCreator, arguments: communityCreatorProfile);
  }

  Future<void> _openAddService() async {
    final service = await Navigator.of(context).push<_CreatorServiceEntry>(
      MaterialPageRoute<_CreatorServiceEntry>(
        builder: (_) => const _CreatorServiceFormScreen(),
      ),
    );
    if (service == null || !mounted) {
      return;
    }
    setState(() {
      _selectedTab = _CreatorDashboardTab.services;
      _services.insert(0, service);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تمت إضافة الخدمة')));
  }

  Future<void> _openAddTerm() async {
    final term = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const _CreatorTermsFormScreen(),
      ),
    );
    if (term == null || term.trim().isEmpty || !mounted) {
      return;
    }
    setState(() {
      _selectedTab = _CreatorDashboardTab.terms;
      _terms.insert(0, term.trim());
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تمت إضافة الشرط')));
  }

  Future<void> _editService(int index) async {
    final service = await Navigator.of(context).push<_CreatorServiceEntry>(
      MaterialPageRoute<_CreatorServiceEntry>(
        builder: (_) =>
            _CreatorServiceFormScreen(initialService: _services[index]),
      ),
    );
    if (service == null || !mounted) {
      return;
    }
    setState(() {
      _services[index] = service;
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم تعديل الخدمة')));
  }

  Future<void> _showServiceActions(int index) async {
    final action = await showModalBottomSheet<_CreatorServiceAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            top: false,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F1D2035),
                    blurRadius: 28,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _CreatorSheetAction(
                    title: 'تعديل',
                    icon: Icons.edit_outlined,
                    onTap: () => Navigator.of(
                      sheetContext,
                    ).pop(_CreatorServiceAction.edit),
                  ),
                  const SizedBox(height: 10),
                  _CreatorSheetAction(
                    title: 'حذف الخدمة',
                    icon: Icons.delete_outline_rounded,
                    danger: true,
                    onTap: () => Navigator.of(
                      sheetContext,
                    ).pop(_CreatorServiceAction.delete),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) {
      return;
    }
    if (action == _CreatorServiceAction.edit) {
      await _editService(index);
      return;
    }
    setState(() {
      _services.removeAt(index);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم حذف الخدمة')));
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
                _CreatorAccountHeader(
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      10,
                      24,
                      MediaQuery.paddingOf(context).bottom + 34,
                    ),
                    children: [
                      const _CreatorWelcomeBlock(),
                      const SizedBox(height: 18),
                      _CreatorMetricsCard(
                        onWalletTap: _openWallet,
                        onViewsTap: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.creatorPoints),
                        onAdsTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.creatorShareWin,
                          arguments: const CreatorShareWinScreenArgs(
                            sourceLabel: 'مركز المبدعين',
                            highlightPointsShortcut: true,
                          ),
                        ),
                        onAudienceTap: _openCreatorProfile,
                      ),
                      const SizedBox(height: 16),
                      _CreatorDashboardTabs(
                        selectedTab: _selectedTab,
                        onSelected: (tab) {
                          setState(() => _selectedTab = tab);
                        },
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: switch (_selectedTab) {
                          _CreatorDashboardTab.orders => _CreatorOrdersPanel(
                            key: const ValueKey('orders'),
                            orders: _orders,
                          ),
                          _CreatorDashboardTab.services =>
                            _CreatorServicesPanel(
                              key: const ValueKey('services'),
                              services: _services,
                              onServiceActions: _showServiceActions,
                            ),
                          _CreatorDashboardTab.terms => _CreatorTermsPanel(
                            key: const ValueKey('terms'),
                            terms: _terms,
                            onAddTerm: _openAddTerm,
                            onFaqTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const _CreatorFaqScreen(),
                              ),
                            ),
                          ),
                        },
                      ),
                      const SizedBox(height: 16),
                      _CreatorFaqLink(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const _CreatorFaqScreen(),
                          ),
                        ),
                      ),
                      if (_selectedTab == _CreatorDashboardTab.services) ...[
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _openAddService,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(60),
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text('أضافة خدمة جديدة'),
                        ),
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

class _CreatorAccountHeader extends StatelessWidget {
  const _CreatorAccountHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: SizedBox(
        height: 58,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: _CreatorCircleButton(
            icon: Icons.arrow_forward_rounded,
            onTap: onBack,
          ),
        ),
      ),
    );
  }
}

class _CreatorCircleButton extends StatelessWidget {
  const _CreatorCircleButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, color: AppColors.title, size: 24),
        ),
      ),
    );
  }
}

class _CreatorWelcomeBlock extends StatelessWidget {
  const _CreatorWelcomeBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'مرحبا يا ......',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.title,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'اخر تحديث في 10/24',
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.disabled,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _CreatorMetricsCard extends StatelessWidget {
  const _CreatorMetricsCard({
    required this.onWalletTap,
    required this.onViewsTap,
    required this.onAdsTap,
    required this.onAudienceTap,
  });

  final VoidCallback onWalletTap;
  final VoidCallback onViewsTap;
  final VoidCallback onAdsTap;
  final VoidCallback onAudienceTap;

  @override
  Widget build(BuildContext context) {
    return _CreatorPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'المحفظة',
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F3F9)),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _CreatorMetricTile(
                  value: '1980 ر.س',
                  label: 'أرباح المشاهدات',
                  onTap: onViewsTap,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _CreatorMetricTile(
                  value: '6800 ر.س',
                  label: 'أرباح الأعلانات',
                  onTap: onAdsTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(
                child: _CreatorMetricTile(
                  value: '170 الف',
                  label: 'مشاهدات الشهر',
                  onTap: onAudienceTap,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _CreatorMetricTile(
                  value: '296 متابع',
                  label: 'متابعين جدد',
                  onTap: onAudienceTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: onWalletTap,
              icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
              label: const Text('فتح المحفظة'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreatorMetricTile extends StatelessWidget {
  const _CreatorMetricTile({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                value,
                textAlign: TextAlign.right,
                maxLines: 1,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.title,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.disabled,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatorDashboardTabs extends StatelessWidget {
  const _CreatorDashboardTabs({
    required this.selectedTab,
    required this.onSelected,
  });

  final _CreatorDashboardTab selectedTab;
  final ValueChanged<_CreatorDashboardTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CreatorTabButton(
            label: 'سجل الطلبات',
            selected: selectedTab == _CreatorDashboardTab.orders,
            onTap: () => onSelected(_CreatorDashboardTab.orders),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _CreatorTabButton(
            label: 'مركز الخدمات',
            selected: selectedTab == _CreatorDashboardTab.services,
            onTap: () => onSelected(_CreatorDashboardTab.services),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _CreatorTabButton(
            label: 'الشروط والاحكام',
            selected: selectedTab == _CreatorDashboardTab.terms,
            onTap: () => onSelected(_CreatorDashboardTab.terms),
          ),
        ),
      ],
    );
  }
}

class _CreatorTabButton extends StatelessWidget {
  const _CreatorTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textMuted;
    return Material(
      color: selected ? AppColors.primarySurface : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 49,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFF1F3F9),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _CreatorOrdersPanel extends StatelessWidget {
  const _CreatorOrdersPanel({super.key, required this.orders});

  final List<_CreatorOrderEntry> orders;

  @override
  Widget build(BuildContext context) {
    return _CreatorPanel(
      title: 'سجل الطلبات',
      child: Column(
        children: [
          const _CreatorOrdersHeader(),
          const SizedBox(height: 12),
          ...orders.map((order) => _CreatorOrderRow(order: order)),
        ],
      ),
    );
  }
}

class _CreatorOrdersHeader extends StatelessWidget {
  const _CreatorOrdersHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _CreatorTableHeader('رقم الطلب')),
        Expanded(child: _CreatorTableHeader('قيمة الطلب')),
        Expanded(child: _CreatorTableHeader('حالة')),
      ],
    );
  }
}

class _CreatorTableHeader extends StatelessWidget {
  const _CreatorTableHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppColors.textMuted,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _CreatorOrderRow extends StatelessWidget {
  const _CreatorOrderRow({required this.order});

  final _CreatorOrderEntry order;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 51,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F3F9))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              order.number,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF323F49),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              order.value,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(child: Center(child: _CreatorStatusChip(order.status))),
        ],
      ),
    );
  }
}

class _CreatorStatusChip extends StatelessWidget {
  const _CreatorStatusChip(this.status);

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'متكمل' => const Color(0xFF1AB385),
      'معلق' => const Color(0xFFF68801),
      _ => AppColors.accentRed,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}

class _CreatorServicesPanel extends StatelessWidget {
  const _CreatorServicesPanel({
    super.key,
    required this.services,
    required this.onServiceActions,
  });

  final List<_CreatorServiceEntry> services;
  final ValueChanged<int> onServiceActions;

  @override
  Widget build(BuildContext context) {
    return _CreatorPanel(
      title: 'مركز الخدمات',
      child: Column(
        children: [
          for (var index = 0; index < services.length; index++)
            _CreatorServiceTile(
              service: services[index],
              onActionsTap: () => onServiceActions(index),
            ),
        ],
      ),
    );
  }
}

class _CreatorServiceTile extends StatelessWidget {
  const _CreatorServiceTile({
    required this.service,
    required this.onActionsTap,
  });

  final _CreatorServiceEntry service;
  final VoidCallback onActionsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(service.icon, color: AppColors.primary, size: 27),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  service.title,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF323F49),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  service.price,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: onActionsTap,
            icon: const Icon(Icons.more_vert_rounded),
            color: AppColors.textMuted,
            tooltip: 'خيارات الخدمة',
          ),
        ],
      ),
    );
  }
}

class _CreatorTermsPanel extends StatelessWidget {
  const _CreatorTermsPanel({
    super.key,
    required this.terms,
    required this.onAddTerm,
    required this.onFaqTap,
  });

  final List<String> terms;
  final VoidCallback onAddTerm;
  final VoidCallback onFaqTap;

  @override
  Widget build(BuildContext context) {
    return _CreatorPanel(
      title: 'الشروط والاحكام',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...terms.map(
            (term) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                term,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF4A5E6D),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              _CreatorFaqPill(onTap: onFaqTap),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onAddTerm,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(57),
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('اضافة شرط جديد'),
          ),
        ],
      ),
    );
  }
}

class _CreatorFaqPill extends StatelessWidget {
  const _CreatorFaqPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySurface,
      borderRadius: BorderRadius.circular(60),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(60),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: Text(
            'الأسئلة الشائعة',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontSize: 17,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _CreatorPanel extends StatelessWidget {
  const _CreatorPanel({this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F3F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(
              title!,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F3F9)),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

class _CreatorFaqLink extends StatelessWidget {
  const _CreatorFaqLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        child: const Text('الأسئلة الشائعة'),
      ),
    );
  }
}

class _CreatorSheetAction extends StatelessWidget {
  const _CreatorSheetAction({
    required this.title,
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.accentRed : AppColors.title;
    return Material(
      color: danger ? const Color(0xFFFFF4F5) : AppColors.primarySurface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 15,
                color: color.withValues(alpha: 0.62),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreatorFaqScreen extends StatelessWidget {
  const _CreatorFaqScreen();

  static const _items = <_CreatorFaqEntry>[
    _CreatorFaqEntry(
      question: '1. متى يتم سحب ارباحي ؟',
      answer:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص هذا النص',
    ),
    _CreatorFaqEntry(
      question: '2. ما هو المبلغ المسموح بسحبه ؟',
      answer:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص',
    ),
    _CreatorFaqEntry(
      question: '3. إدارة الفاتورة:',
      answer:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة',
    ),
    _CreatorFaqEntry(
      question: '4. إنهاء الحجز :',
      answer:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك',
    ),
    _CreatorFaqEntry(
      question: '5. حدود المسؤولية:',
      answer:
          'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة، لقد تم توليد هذا النص مولد النص يمكنك أن تولد مثل هذا النص هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة',
    ),
    _CreatorFaqEntry(
      question: '6. القانون الحاكم:',
      answer:
          'تخضع هذه الشروط لقوانين [ولايتك القضائية]. ,سيتم حل أي نزاعات من خلال التحكيم وفقًا لـ [قواعد التحكيم].',
    ),
  ];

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
                _CreatorFormHeader(
                  title: 'الأسئلة الشائعة',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Scrollbar(
                    radius: const Radius.circular(1000),
                    child: ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        24,
                        72,
                        24,
                        MediaQuery.paddingOf(context).bottom + 34,
                      ),
                      itemBuilder: (context, index) =>
                          _CreatorFaqArticle(item: _items[index]),
                      separatorBuilder: (_, _) => const SizedBox(height: 24),
                      itemCount: _items.length,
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

class _CreatorFaqArticle extends StatelessWidget {
  const _CreatorFaqArticle({required this.item});

  final _CreatorFaqEntry item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          item.question,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.title,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          item.answer,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.title,
            fontSize: 18,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _CreatorTermsFormScreen extends StatefulWidget {
  const _CreatorTermsFormScreen();

  @override
  State<_CreatorTermsFormScreen> createState() =>
      _CreatorTermsFormScreenState();
}

class _CreatorTermsFormScreenState extends State<_CreatorTermsFormScreen> {
  late final TextEditingController _termsController;

  @override
  void initState() {
    super.initState();
    _termsController = TextEditingController();
  }

  @override
  void dispose() {
    _termsController.dispose();
    super.dispose();
  }

  void _submit() {
    final terms = _termsController.text.trim();
    if (terms.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('اكتب الشروط أولا')));
      return;
    }
    Navigator.of(context).pop(terms);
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
                _CreatorFormHeader(
                  title: 'أضافة الشروط والاحكام',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 52, 24, 28),
                    children: [
                      _CreatorInputField(
                        controller: _termsController,
                        hint: 'أضافة شروط المكان',
                        maxLines: 18,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    10,
                    24,
                    MediaQuery.paddingOf(context).bottom + 14,
                  ),
                  child: FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(60),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('اضافة'),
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

class _CreatorServiceFormScreen extends StatefulWidget {
  const _CreatorServiceFormScreen({this.initialService});

  final _CreatorServiceEntry? initialService;

  @override
  State<_CreatorServiceFormScreen> createState() =>
      _CreatorServiceFormScreenState();
}

class _CreatorServiceFormScreenState extends State<_CreatorServiceFormScreen> {
  static const _platforms = <String>[
    'تويتر',
    'سناب شات',
    'فيسبوك',
    'انستقرام',
    'يوتيوب',
  ];

  late String _selectedPlatform;
  late final TextEditingController _countController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialService;
    _selectedPlatform = _platforms.firstWhere(
      (platform) => initial?.title.contains(platform) ?? false,
      orElse: () => _platforms.first,
    );
    _countController = TextEditingController(
      text: _extractCount(initial?.title),
    );
    _descriptionController = TextEditingController(
      text: initial == null ? '' : 'خدمة منشورة في مركز المبدعين',
    );
    _priceController = TextEditingController(
      text: initial?.price.replaceAll(' ر.س', '') ?? '',
    );
  }

  @override
  void dispose() {
    _countController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  static String _extractCount(String? title) {
    if (title == null) {
      return '';
    }
    final match = RegExp(r'عدد\s*:\s*(\d+)').firstMatch(title);
    return match?.group(1) ?? '';
  }

  Future<void> _selectPlatform() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            top: false,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ..._platforms.map(
                    (platform) => ListTile(
                      onTap: () => Navigator.of(sheetContext).pop(platform),
                      title: Text(platform, textAlign: TextAlign.right),
                      trailing: platform == _selectedPlatform
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (selected == null || !mounted) {
      return;
    }
    setState(() => _selectedPlatform = selected);
  }

  void _submit() {
    final count = _countController.text.trim();
    final price = _priceController.text.trim();
    if (count.isEmpty || price.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب عدد البوستات والتكلفة')),
      );
      return;
    }
    final icon = switch (_selectedPlatform) {
      'سناب شات' => Icons.bolt_outlined,
      'فيسبوك' => Icons.facebook_rounded,
      'انستقرام' => Icons.camera_alt_outlined,
      'يوتيوب' => Icons.smart_display_outlined,
      _ => Icons.alternate_email_rounded,
    };
    Navigator.of(context).pop(
      _CreatorServiceEntry(
        title: '$_selectedPlatform بوست (عدد : $count )',
        price: '$price ر.س',
        icon: icon,
      ),
    );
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
                _CreatorFormHeader(
                  title: 'أضافة خدمة جديدة',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 52, 24, 28),
                    children: [
                      _CreatorPlatformField(
                        value: _selectedPlatform,
                        onTap: _selectPlatform,
                      ),
                      const SizedBox(height: 24),
                      _CreatorInputField(
                        controller: _countController,
                        hint: 'عدد البوستات',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 24),
                      _CreatorInputField(
                        controller: _descriptionController,
                        hint: 'وصف بسيط عن الخدمة',
                        maxLines: 7,
                      ),
                      const SizedBox(height: 24),
                      _CreatorInputField(
                        controller: _priceController,
                        hint: 'التكلفة',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    10,
                    24,
                    MediaQuery.paddingOf(context).bottom + 14,
                  ),
                  child: FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(60),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      widget.initialService == null ? 'اضافة' : 'تعديل',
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

class _CreatorFormHeader extends StatelessWidget {
  const _CreatorFormHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: SizedBox(
        height: 55,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.title,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _CreatorCircleButton(
                icon: Icons.arrow_forward_rounded,
                onTap: onBack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatorPlatformField extends StatelessWidget {
  const _CreatorPlatformField({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 61,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Text(
              'تحديد المنصة',
              textDirection: TextDirection.rtl,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
            const Spacer(),
            const Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Text(
              value,
              textDirection: TextDirection.rtl,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatorInputField extends StatelessWidget {
  const _CreatorInputField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: maxLines,
      keyboardType: keyboardType,
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        hintText: hint,
        hintTextDirection: TextDirection.rtl,
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.placeholder,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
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

enum _CreatorDashboardTab { terms, services, orders }

enum _CreatorServiceAction { edit, delete }

class _CreatorServiceEntry {
  const _CreatorServiceEntry({
    required this.title,
    required this.price,
    required this.icon,
  });

  final String title;
  final String price;
  final IconData icon;
}

class _CreatorOrderEntry {
  const _CreatorOrderEntry({
    required this.number,
    required this.value,
    required this.status,
  });

  final String number;
  final String value;
  final String status;
}

class _CreatorFaqEntry {
  const _CreatorFaqEntry({required this.question, required this.answer});

  final String question;
  final String answer;
}
