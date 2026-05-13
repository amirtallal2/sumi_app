import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../data/community_data.dart';
import 'community_screen.dart';
import 'community_shared.dart';

class CommunityPostDetailsScreen extends StatefulWidget {
  const CommunityPostDetailsScreen({
    super.key,
    this.post = communityDetailPost,
    this.initialComment = '',
  });

  final CommunityPost post;
  final String initialComment;

  @override
  State<CommunityPostDetailsScreen> createState() =>
      _CommunityPostDetailsScreenState();
}

class _CommunityPostDetailsScreenState
    extends State<CommunityPostDetailsScreen> {
  late final TextEditingController _commentController;
  late final FocusNode _commentFocusNode;
  late final List<CommunityReply> _replies;

  @override
  void initState() {
    super.initState();
    _replies = List<CommunityReply>.from(communityReplies);
    _commentController = TextEditingController(text: widget.initialComment)
      ..addListener(_handleCommentChanged);
    _commentFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _commentController
      ..removeListener(_handleCommentChanged)
      ..dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  void _handleCommentChanged() => setState(() {});

  void _focusComposer({String? replyTo}) {
    if (replyTo != null && _commentController.text.trim().isEmpty) {
      _commentController.text = '@$replyTo ';
      _commentController.selection = TextSelection.fromPosition(
        TextPosition(offset: _commentController.text.length),
      );
    }

    _commentFocusNode.requestFocus();
  }

  void _submitComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _replies.insert(
        0,
        CommunityReply(
          author: 'شمس الأميره',
          badge: 'متابع',
          timeAgo: 'الآن',
          content: text,
          avatarPath: CommunityBuilderAssets.headerAvatar,
          profileRouteName: AppRoutes.communityProfile,
        ),
      );
      _commentController.clear();
    });

    _commentFocusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      bottomNavigationBar: const CommunityBottomNavigation(
        currentTab: CommunityNavTab.community,
      ),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                const _DetailsHeader(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 192),
                    children: [
                      CommunityPostCard(
                        post: widget.post,
                        onProfileTap: widget.post.profileRouteName == null
                            ? null
                            : () => Navigator.of(context).pushNamed(
                                widget.post.profileRouteName!,
                                arguments: communityArgumentsForIdentity(
                                  routeName: widget.post.profileRouteName!,
                                  title: widget.post.author,
                                  avatarPath: widget.post.avatarPath,
                                  subtitle: widget.post.badge,
                                ),
                              ),
                        onHashTagTap: (_) => Navigator.of(context).pushNamed(
                          AppRoutes.communityTopic,
                          arguments: communityDefaultTopic,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const _CommentsHeader(),
                      const SizedBox(height: 10),
                      ..._replies.map(
                        (reply) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ReplyCard(
                            reply: reply,
                            onReplyTap: () =>
                                _focusComposer(replyTo: reply.author),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 86 + MediaQuery.viewInsetsOf(context).bottom,
              child: _InlineCommentComposer(
                controller: _commentController,
                focusNode: _commentFocusNode,
                onSend: _submitComment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineCommentComposer extends StatelessWidget {
  const _InlineCommentComposer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: Row(
        children: [
          CommunityCircleActionButton(
            onTap: hasText ? onSend : null,
            size: 52,
            backgroundColor: AppColors.primary,
            borderColor: AppColors.primary,
            child: const Icon(
              Icons.mode_comment_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textAlign: TextAlign.right,
                minLines: 1,
                maxLines: 3,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF323F49),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
                decoration: InputDecoration.collapsed(
                  hintText: 'اكتب تعليقك..',
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsHeader extends StatelessWidget {
  const _DetailsHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'تفاصيل المنشور',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.title,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: CommunityBackButton(),
          ),
        ],
      ),
    );
  }
}

class _CommentsHeader extends StatelessWidget {
  const _CommentsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'التعليقات',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.title,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Container(
          width: 82,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'الاحدث',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primary,
                size: 15,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReplyCard extends StatefulWidget {
  const _ReplyCard({required this.reply, required this.onReplyTap});

  final CommunityReply reply;
  final VoidCallback onReplyTap;

  @override
  State<_ReplyCard> createState() => _ReplyCardState();
}

class _ReplyCardState extends State<_ReplyCard> {
  bool _isLiked = false;
  int _likesCount = 0;

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      if (_isLiked) {
        _likesCount += 1;
      } else if (_likesCount > 0) {
        _likesCount -= 1;
      }
    });
  }

  void _openProfile() {
    final routeName = widget.reply.profileRouteName;
    if (routeName == null) {
      return;
    }
    Navigator.of(context).pushNamed(
      routeName,
      arguments: communityArgumentsForIdentity(
        routeName: routeName,
        title: widget.reply.author,
        avatarPath: widget.reply.avatarPath,
        subtitle: widget.reply.badge,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reply = widget.reply;
    final canOpenProfile = reply.profileRouteName != null;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF8F8F8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              InkWell(
                onTap: canOpenProfile ? _openProfile : null,
                borderRadius: BorderRadius.circular(20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    reply.avatarPath,
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 96,
                margin: const EdgeInsets.only(top: 10),
                color: const Color(0xFFF8F8F8),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CommunityFooterAction(
                      label: 'اعجبني',
                      icon: _isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      filled: _isLiked,
                      onTap: _toggleLike,
                    ),
                    const SizedBox(width: 14),
                    CommunityFooterAction(
                      label: 'أضف رد',
                      icon: Icons.mode_comment_outlined,
                      onTap: widget.onReplyTap,
                    ),
                    const Spacer(),
                    Text(
                      reply.timeAgo,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFB6C3CD),
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      '$_likesCount اعجبني',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFB6C3CD),
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        height: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Text(
                  reply.content,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.title,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: canOpenProfile ? _openProfile : null,
                      child: Text(
                        reply.author,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.title,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1,
                        ),
                      ),
                    ),
                    if (reply.badge.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Container(
                        height: 19,
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.textSoft,
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          reply.badge,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textSoft,
                                fontSize: 8,
                                fontWeight: FontWeight.w500,
                                height: 1,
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
    );
  }
}
