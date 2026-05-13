import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../community/presentation/data/community_data.dart';
import '../../../community/presentation/screens/community_shared.dart';
import '../../../store/presentation/screens/store_message_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final List<_NotificationEntryState> _entries;
  late final TextEditingController _searchController;
  bool _showUnreadOnly = false;

  List<_NotificationEntryState> get _visibleEntries {
    Iterable<_NotificationEntryState> result = _entries;
    if (_showUnreadOnly) {
      result = result.where((entry) => !entry.isRead);
    }
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      result = result.where(
        (entry) =>
            entry.actorName.contains(query) ||
            entry.title.contains(query) ||
            entry.preview.contains(query),
      );
    }
    return result.toList(growable: false);
  }

  bool get _isEmpty => _visibleEntries.isEmpty;

  @override
  void initState() {
    super.initState();
    _entries = _seedNotifications
        .map(_NotificationEntryState.new)
        .toList(growable: true);
    _searchController = TextEditingController()
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearNotifications() {
    setState(() {
      _entries.clear();
    });
  }

  void _openEntry(_NotificationEntryState entry) {
    setState(() => entry.isRead = true);
    Navigator.of(
      context,
    ).pushNamed(entry.entry.routeName, arguments: entry.entry.arguments);
  }

  Future<void> _showEntryOptions(_NotificationEntryState entry) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) =>
          _NotificationOptionsSheet(isRead: entry.isRead),
    );
    if (!mounted || action == null) {
      return;
    }
    if (action == 'delete') {
      setState(() => _entries.remove(entry));
      return;
    }
    if (action == 'toggle-read') {
      setState(() => entry.isRead = !entry.isRead);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const CommunityBottomNavigation(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _NotificationsHeader(
              isActive: !_isEmpty,
              onMarkAllTap: _clearNotifications,
              controller: _searchController,
              showUnreadOnly: _showUnreadOnly,
              onToggleUnread: () =>
                  setState(() => _showUnreadOnly = !_showUnreadOnly),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _isEmpty
                    ? const _EmptyNotificationsView()
                    : ListView.separated(
                        key: const ValueKey('notifications-list'),
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 108),
                        itemCount: _visibleEntries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final entry = _visibleEntries[index];
                          return _NotificationCard(
                            entry: entry,
                            onTap: () => _openEntry(entry),
                            onLongPress: () => _showEntryOptions(entry),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsHeader extends StatelessWidget {
  const _NotificationsHeader({
    required this.isActive,
    required this.onMarkAllTap,
    required this.controller,
    required this.showUnreadOnly,
    required this.onToggleUnread,
  });

  final bool isActive;
  final VoidCallback onMarkAllTap;
  final TextEditingController controller;
  final bool showUnreadOnly;
  final VoidCallback onToggleUnread;

  @override
  Widget build(BuildContext context) {
    final actionColor = isActive ? AppColors.primary : const Color(0xFFC2CDD6);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Column(
        children: [
          Row(
            children: [
              const CommunityBackButton(),
              const Spacer(),
              Text(
                'الإشعارات',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.title,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              CommunityCircleActionButton(
                onTap: onMarkAllTap,
                size: 40,
                backgroundColor: Colors.white,
                child: SvgPicture.string(
                  _NotificationsSvgs.listCheck,
                  width: 18,
                  height: 18,
                  colorFilter: ColorFilter.mode(actionColor, BlendMode.srcIn),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: onToggleUnread,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: showUnreadOnly
                        ? AppColors.primarySurface
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: showUnreadOnly
                          ? AppColors.primary.withValues(alpha: 0.18)
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    showUnreadOnly ? 'غير المقروءة فقط' : 'كل الإشعارات',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: showUnreadOnly
                          ? AppColors.primary
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: controller,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'ابحث داخل الإشعارات',
                      hintStyle: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.textSoft),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      suffixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.textSoft,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyNotificationsView extends StatelessWidget {
  const _EmptyNotificationsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('notifications-empty'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/community/notification_empty_state.png',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),
            Text(
              'لا يوجد تفاعلات جديدة',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF2B2F4E),
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'اذهب وتفاعل داخل المجتمع',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.entry,
    required this.onTap,
    required this.onLongPress,
  });

  final _NotificationEntryState entry;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              entry.avatarPath,
              width: 36,
              height: 36,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: entry.isRead ? Colors.white : const Color(0xFFFBF7FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: entry.isRead
                      ? const Color(0xFFF1F3F9)
                      : const Color(0xFFE9DAF6),
                ),
              ),
              child: switch (entry.type) {
                _NotificationType.comment => _CommentNotificationContent(
                  entry: entry,
                ),
                _NotificationType.message => _MessageNotificationContent(
                  entry: entry,
                ),
                _NotificationType.reaction => _ReactionNotificationContent(
                  entry: entry,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentNotificationContent extends StatelessWidget {
  const _CommentNotificationContent({required this.entry});

  final _NotificationEntryState entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _NotificationTimestamp(timeAgo: entry.timeAgo),
        const SizedBox(height: 8),
        RichText(
          textAlign: TextAlign.right,
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
            children: [
              TextSpan(
                text: entry.actorName,
                style: const TextStyle(color: AppColors.primary),
              ),
              TextSpan(text: ' ${entry.title}'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          entry.preview,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF626C83),
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFF1F3F9)),
          ),
          child: Wrap(
            alignment: WrapAlignment.start,
            spacing: 4,
            children: [
              Text(
                'بخصوص حدث ',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF96A0B6),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                '#تقني',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF1AB385),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Text(
                '#كورس_احمد_ابراهيم',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFF68801),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'عرض المنشور',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _MessageNotificationContent extends StatelessWidget {
  const _MessageNotificationContent({required this.entry});

  final _NotificationEntryState entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _NotificationTimestamp(timeAgo: entry.timeAgo),
        const SizedBox(height: 8),
        RichText(
          textAlign: TextAlign.right,
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
            children: [
              TextSpan(
                text: entry.actorName,
                style: const TextStyle(color: AppColors.primary),
              ),
              TextSpan(text: ' ${entry.title}'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          entry.preview,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(0xFF626C83),
            fontSize: 12,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ReactionNotificationContent extends StatelessWidget {
  const _ReactionNotificationContent({required this.entry});

  final _NotificationEntryState entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _NotificationTimestamp(timeAgo: entry.timeAgo),
        const SizedBox(height: 8),
        RichText(
          textAlign: TextAlign.right,
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
            children: [
              TextSpan(
                text: entry.actorName,
                style: const TextStyle(color: AppColors.primary),
              ),
              TextSpan(text: ' ${entry.title}'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(minWidth: 59, minHeight: 30),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.warningBackground,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            entry.reactionLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF633701),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationTimestamp extends StatelessWidget {
  const _NotificationTimestamp({required this.timeAgo});

  final String timeAgo;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        timeAgo,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: const Color(0xFF626C83),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

enum _NotificationType { comment, message, reaction }

class _NotificationEntry {
  const _NotificationEntry({
    required this.type,
    required this.actorName,
    required this.title,
    required this.preview,
    required this.timeAgo,
    required this.avatarPath,
    this.reactionLabel = '',
    this.routeName = AppRoutes.communityPostDetails,
    this.arguments,
  });

  final _NotificationType type;
  final String actorName;
  final String title;
  final String preview;
  final String timeAgo;
  final String avatarPath;
  final String reactionLabel;
  final String routeName;
  final Object? arguments;
}

class _NotificationEntryState {
  _NotificationEntryState(this.entry);

  final _NotificationEntry entry;
  bool isRead = false;

  _NotificationType get type => entry.type;
  String get actorName => entry.actorName;
  String get title => entry.title;
  String get preview => entry.preview;
  String get timeAgo => entry.timeAgo;
  String get avatarPath => entry.avatarPath;
  String get reactionLabel => entry.reactionLabel;
}

class _NotificationOptionsSheet extends StatelessWidget {
  const _NotificationOptionsSheet({required this.isRead});

  final bool isRead;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'خيارات الإشعار',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.title,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              onTap: () => Navigator.of(context).pop('toggle-read'),
              leading: Icon(
                isRead ? Icons.mark_email_unread_outlined : Icons.done_all,
                color: AppColors.primary,
              ),
              title: Text(
                isRead ? 'وضع كغير مقروء' : 'تحديد كمقروء',
                textAlign: TextAlign.right,
              ),
            ),
            ListTile(
              onTap: () => Navigator.of(context).pop('delete'),
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.redAccent,
              ),
              title: const Text('حذف الإشعار', textAlign: TextAlign.right),
            ),
          ],
        ),
      ),
    );
  }
}

final _seedNotifications = <_NotificationEntry>[
  _NotificationEntry(
    type: _NotificationType.comment,
    actorName: 'احمد سمير',
    title: 'قام بالتعليق على منشورك',
    preview: 'فعلا اليوم كان جميل جدا بس انا مهتم جدا اعرف ال....',
    timeAgo: 'منذ 20 دقيقة',
    avatarPath: 'assets/images/community/community_reply_avatar_1.png',
    arguments: CommunityPostDetailsArgs(post: communityDetailPost),
  ),
  _NotificationEntry(
    type: _NotificationType.reaction,
    actorName: 'امير سعيد',
    title: 'قام بالتفاعل على منشورك',
    preview: '',
    timeAgo: 'منذ 20 دقيقة',
    avatarPath: 'assets/images/community/community_reply_avatar_2.png',
    reactionLabel: '👀 11',
    arguments: CommunityPostDetailsArgs(post: communityDetailPost),
  ),
  _NotificationEntry(
    type: _NotificationType.reaction,
    actorName: 'امير سعيد',
    title: 'قام بالتفاعل على منشورك',
    preview: '',
    timeAgo: 'منذ 20 دقيقة',
    avatarPath: 'assets/images/community/community_post_avatar_main.png',
    reactionLabel: '❤️ 405',
    arguments: CommunityPostDetailsArgs(post: communityFeedPosts.first),
  ),
  _NotificationEntry(
    type: _NotificationType.message,
    actorName: 'متجر سومي',
    title: 'أرسل لك رسالة بخصوص طلبك',
    preview: 'تم تحديث حالة الطلب ويمكنك متابعة الشحنة الآن.',
    timeAgo: 'منذ ساعة',
    avatarPath: 'assets/images/community/community_header_avatar.png',
    routeName: AppRoutes.storeMessage,
    arguments: const StoreMessageArgs(
      initialMessage: 'مرحبًا، أحتاج متابعة بخصوص تحديث حالة طلبي.',
    ),
  ),
];

abstract final class _NotificationsSvgs {
  static const listCheck = '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11 6L21 6.00072M11 12L21 12.0007M11 18L21 18.0007M3 11.9444L4.53846 13.5L8 10M3 5.94444L4.53846 7.5L8 4M4.5 18H4.51M5 18C5 18.2761 4.77614 18.5 4.5 18.5C4.22386 18.5 4 18.2761 4 18C4 17.7239 4.22386 17.5 4.5 17.5C4.77614 17.5 5 17.7239 5 18Z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';
}
