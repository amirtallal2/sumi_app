import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/store_profile_data.dart';
import 'order_tracking_screen.dart';

class StoreMessageArgs {
  const StoreMessageArgs({this.initialMessage, this.trackedOrderQuery});

  final String? initialMessage;
  final String? trackedOrderQuery;
}

class StoreMessageScreen extends StatefulWidget {
  const StoreMessageScreen({super.key, this.args = const StoreMessageArgs()});

  final StoreMessageArgs args;

  @override
  State<StoreMessageScreen> createState() => _StoreMessageScreenState();
}

class _StoreMessageScreenState extends State<StoreMessageScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final List<StoreChatMessage> _messages = List.of(storeChatMessages);
  bool _isStoreTyping = false;

  static const _quickReplies = <String>[
    'أرغب في تأكيد الموعد',
    'هل يمكن تغيير التوقيت؟',
    'ما هي التفاصيل المطلوبة؟',
    'شكرًا، سأكون في الموعد',
  ];

  static const _assistantActions = <({String label, IconData icon})>[
    (label: 'زيارة المتجر', icon: Icons.storefront_outlined),
    (label: 'تتبع الطلبات', icon: Icons.local_shipping_outlined),
    (label: 'الدعم', icon: Icons.support_agent_outlined),
  ];

  @override
  void initState() {
    super.initState();
    final initialMessage = widget.args.initialMessage?.trim();
    if (initialMessage != null && initialMessage.isNotEmpty) {
      _messageController.text = initialMessage;
      _messageController.selection = TextSelection.collapsed(
        offset: initialMessage.length,
      );
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.storeProfile),
                    borderRadius: BorderRadius.circular(999),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          beautyStoreProfile.name,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppColors.title,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          radius: 18,
                          backgroundImage: AssetImage(
                            beautyStoreProfile.imagePath,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'اليوم 2025/1/22 الساعة 04:11',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                itemCount: _messages.length + (_isStoreTyping ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (_isStoreTyping && index == _messages.length) {
                    return Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 220),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'المتجر يكتب الآن...',
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                        ),
                      ),
                    );
                  }
                  final item = _messages[index];
                  return Align(
                    alignment: item.isFromStore
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.centerEnd,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 290),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: item.isFromStore
                            ? Colors.white
                            : AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.text,
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.title,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                scrollDirection: Axis.horizontal,
                reverse: false,
                itemBuilder: (context, index) {
                  final action = _assistantActions[index];
                  return ActionChip(
                    avatar: Icon(
                      action.icon,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    label: Text(action.label),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w700,
                    ),
                    onPressed: () => _handleAssistantAction(action.label),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemCount: _assistantActions.length,
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                scrollDirection: Axis.horizontal,
                reverse: false,
                itemBuilder: (context, index) {
                  final reply = _quickReplies[index];
                  return ActionChip(
                    label: Text(reply),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.title,
                      fontWeight: FontWeight.w600,
                    ),
                    onPressed: () => _sendMessage(reply),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemCount: _quickReplies.length,
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => _sendMessage(),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        textAlign: TextAlign.right,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: 'اكتب رسالتك هنا..',
                          prefixIcon: IconButton(
                            onPressed: () => _insertEmoji('😊'),
                            icon: const Icon(
                              Icons.emoji_emotions_outlined,
                              size: 20,
                              color: AppColors.textMuted,
                            ),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8F9FB),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage([String? presetText]) {
    final text = (presetText ?? _messageController.text).trim();
    if (text.isEmpty) {
      return;
    }
    setState(() {
      _messages.add(StoreChatMessage(text: text, isFromStore: false));
      if (presetText == null) {
        _messageController.clear();
      }
    });
    _scrollToLatest();
    unawaited(_simulateStoreReply(text));
  }

  Future<void> _simulateStoreReply(String userText) async {
    setState(() => _isStoreTyping = true);
    _scrollToLatest();
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (!mounted) {
      return;
    }
    final reply = userText.contains('تغيير')
        ? 'أكيد، متاح تعديل الوقت. ارسلي الوقت المناسب لك وسنؤكد الحجز فورًا.'
        : userText.contains('التفاصيل')
        ? 'تم تجهيز كل التفاصيل، فقط احضري قبل الموعد بعشر دقائق وسيكون كل شيء جاهز.'
        : 'شكرًا لك، تم تحديث المحادثة وسنؤكد لك كل التفاصيل في الحال.';
    setState(() {
      _isStoreTyping = false;
      _messages.add(StoreChatMessage(text: reply, isFromStore: true));
    });
    _scrollToLatest();
  }

  void _handleAssistantAction(String label) {
    switch (label) {
      case 'زيارة المتجر':
        Navigator.of(context).pushNamed(AppRoutes.storeProfile);
        return;
      case 'تتبع الطلبات':
        Navigator.of(context).pushNamed(
          AppRoutes.orderTracking,
          arguments: OrderTrackingArgs(initialQuery: _trackedOrderQuery),
        );
        return;
      case 'الدعم':
        _sendMessage('أحتاج دعمًا بخصوص طلبي الحالي.');
        return;
    }
  }

  String get _trackedOrderQuery {
    final explicitQuery = widget.args.trackedOrderQuery?.trim() ?? '';
    if (explicitQuery.isNotEmpty) {
      return explicitQuery;
    }
    final sourceText = [
      if (widget.args.initialMessage != null) widget.args.initialMessage!,
      ..._messages.map((message) => message.text),
    ].join(' ');
    final match = RegExp(r'#?(\d{6,})').firstMatch(sourceText);
    return match?.group(1) ?? '';
  }

  void _insertEmoji(String emoji) {
    final selection = _messageController.selection;
    final text = _messageController.text;
    final start = selection.start < 0 ? text.length : selection.start;
    final end = selection.end < 0 ? text.length : selection.end;
    final nextText = text.replaceRange(start, end, '$emoji ');
    _messageController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + emoji.length + 1),
    );
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }
}
