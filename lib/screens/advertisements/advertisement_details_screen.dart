import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/advertisement_model.dart';
import '../../models/comment_model.dart';
import '../../providers/advertisement_provider.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/advertisement_card.dart';
import '../../widgets/aangan/aangan.dart';

class AdvertisementDetailsScreen extends StatefulWidget {
  final AdvertisementModel ad;

  const AdvertisementDetailsScreen({super.key, required this.ad});

  @override
  State<AdvertisementDetailsScreen> createState() =>
      _AdvertisementDetailsScreenState();
}

class _AdvertisementDetailsScreenState
    extends State<AdvertisementDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  CommentModel? _replyingTo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdvertisementProvider>().loadComments(widget.ad.id);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    final adProvider = context.read<AdvertisementProvider>();
    final success = await adProvider.addComment(
      adId: widget.ad.id,
      content: content,
      parentId: _replyingTo?.parentId ?? _replyingTo?.id,
    );

    if (success) {
      _commentController.clear();
      _commentFocusNode.unfocus();
      setState(() {
        _replyingTo = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.saffron600,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('પોસ્ટ', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Post Details', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kFormContentWidth),
          child: Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Consumer<AdvertisementProvider>(
                        builder: (context, provider, _) {
                          final ad = provider.advertisements.firstWhere(
                            (a) => a.id == widget.ad.id,
                            orElse: () => provider.userAdvertisements.firstWhere(
                              (a) => a.id == widget.ad.id,
                              orElse: () => widget.ad,
                            ),
                          );
                          return AdvertisementCard(
                            ad: ad,
                            index: 0,
                            showActions: true,
                            tapToOpen: false,
                          );
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s4, AppSpacing.s3,
                            AppSpacing.s4, AppSpacing.s2),
                        child: Row(
                          children: [
                            Text(
                              'Comments',
                              style: AppTextStyles.title(context.clrInk),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Consumer<AdvertisementProvider>(
                              builder: (context, provider, _) {
                                final loaded = provider.getComments(widget.ad.id);
                                final ad = provider.advertisements.firstWhere(
                                  (a) => a.id == widget.ad.id,
                                  orElse: () => provider.userAdvertisements.firstWhere(
                                    (a) => a.id == widget.ad.id,
                                    orElse: () => widget.ad,
                                  ),
                                );
                                final count = loaded.isEmpty
                                    ? ad.commentCount
                                    : loaded.fold<int>(
                                        0, (s, c) => s + 1 + c.replies.length);
                                return GamChip(
                                  count.toString(),
                                  tone: GamChipTone.saffron,
                                  compact: true,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Consumer<AdvertisementProvider>(
                      builder: (context, adProvider, child) {
                        final comments =
                            adProvider.getComments(widget.ad.id);

                        if (comments.isEmpty) {
                          return SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s10),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline_rounded,
                                      size: 40,
                                      color: context.clrBorder,
                                    ),
                                    const SizedBox(height: AppSpacing.s4),
                                    Text(
                                      'No comments yet.\nStart the conversation!',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.bodyMedium(
                                          context.clrInk4),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        return SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _CommentTile(
                              comment: comments[index],
                              onReplyTap: (parentComment) {
                                setState(() {
                                  _replyingTo = parentComment;
                                });
                                if (parentComment.parentId != null) {
                                  _commentController.text = '@${parentComment.userName} ';
                                } else {
                                  _commentController.clear();
                                }
                                _commentFocusNode.requestFocus();
                              },
                            ),
                            childCount: comments.length,
                          ),
                        );
                      },
                    ),
                    const SliverPadding(
                        padding: EdgeInsets.only(bottom: 100)),
                  ],
                ),
              ),
              _buildCommentInput(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.s4,
        top: AppSpacing.s3,
        left: AppSpacing.s4,
        right: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: context.clrPaper,
        border: Border(
          top: BorderSide(color: context.clrBorder),
        ),
        boxShadow: AppShadows.level2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_replyingTo != null) _buildReplyPreview(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4),
                  decoration: BoxDecoration(
                    color: context.clrSand50,
                    borderRadius:
                        BorderRadius.circular(AppRadii.pill),
                    border: Border.all(color: context.clrBorder),
                  ),
                  child: TextField(
                    controller: _commentController,
                    focusNode: _commentFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Share your thoughts…',
                      hintStyle:
                          AppTextStyles.bodyMedium(context.clrInk4),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s3),
                    ),
                    style: AppTextStyles.bodyMedium(context.clrInk),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Consumer<AdvertisementProvider>(
                builder: (context, provider, _) {
                  return GestureDetector(
                    onTap:
                        provider.isActionLoading ? null : _submitComment,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.saffron500,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: provider.isActionLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.send_rounded,
                              color: Colors.white, size: 18),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.saffron500,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Replying to ${_replyingTo!.userName ?? 'User'}',
                  style: AppTextStyles.bodySmall(AppColors.saffron600).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _replyingTo!.content,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall(context.clrInk3),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: context.clrInk4,
            ),
            onPressed: () {
              setState(() {
                _replyingTo = null;
                _commentController.clear();
              });
            },
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final CommentModel comment;
  final bool isReply;
  final Function(CommentModel) onReplyTap;

  const _CommentTile({
    required this.comment,
    this.isReply = false,
    required this.onReplyTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          isReply ? 52 : AppSpacing.s4, AppSpacing.s4,
          AppSpacing.s4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GamAvatar(
                name: comment.userName ?? '?',
                imageUrl: comment.userProfileImage,
                size: isReply ? 28 : 36,
                hue: 30,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.s3),
                      decoration: BoxDecoration(
                        color: context.clrSand50,
                        borderRadius: BorderRadius.only(
                          topRight: const Radius.circular(AppRadii.r4),
                          bottomLeft:
                              const Radius.circular(AppRadii.r4),
                          bottomRight:
                              const Radius.circular(AppRadii.r4),
                          topLeft: Radius.circular(
                              isReply ? AppRadii.r1 : AppRadii.r1),
                        ),
                        border: Border.all(color: context.clrBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            comment.userName ?? 'User',
                            style:
                                AppTextStyles.labelLarge(context.clrInk),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            comment.content,
                            style: AppTextStyles.bodyMedium(
                                context.clrInk2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          _formatDate(comment.createdAt),
                          style: AppTextStyles.bodySmall(context.clrInk4),
                        ),
                        const SizedBox(width: AppSpacing.s2),
                        Text('•', style: AppTextStyles.bodySmall(context.clrInk4)),
                        const SizedBox(width: AppSpacing.s2),
                        GestureDetector(
                          onTap: () => onReplyTap(comment),
                          child: Text(
                            'Reply',
                            style: AppTextStyles.labelMedium(AppColors.saffron600).copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (comment.replies.isNotEmpty)
            ...comment.replies.map((reply) => _CommentTile(
                  comment: reply,
                  isReply: true,
                  onReplyTap: onReplyTap,
                )),
        ],
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'just now';
    }
  }
}
