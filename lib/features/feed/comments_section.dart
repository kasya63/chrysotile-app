import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:chrysotile_app/core/models/auth_models.dart';
import 'package:chrysotile_app/features/auth/auth_providers.dart';
import 'package:chrysotile_app/features/auth/login_screen.dart';
import 'package:chrysotile_app/features/feed/feed_providers.dart';
import 'package:chrysotile_app/features/feed/moderation_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommentsSection extends ConsumerStatefulWidget {
  const CommentsSection({super.key, required this.postId});

  final int postId;

  @override
  ConsumerState<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends ConsumerState<CommentsSection> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _submitting = false;
  String? _error;

  /// Comment the user is replying to (null — a new top-level comment).
  ArticleComment? _replyTo;

  /// Votes made in this session, shown before the server confirms them.
  final Map<int, ArticleComment> _voted = {};

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Shows a message if the section is still on screen; the text is picked
  /// only then, so it is safe to call after an `await`.
  void _toast(String Function(AppLocalizations l) message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message(context.l10n))),
    );
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final target = _replyTo;
      // One level of replies: a reply to a reply goes to the same thread,
      // with «@Имя» so it is clear whom it answers.
      final parent = target == null
          ? 0
          : (target.parent > 0 ? target.parent : target.id);
      final content = target != null &&
              target.parent > 0 &&
              !text.startsWith('@${target.author}')
          ? '@${target.author}, $text'
          : text;
      await ref.read(apiProvider).createComment(
            postId: widget.postId,
            content: content,
            parent: parent,
          );
      _controller.clear();
      setState(() => _replyTo = null);
      ref.invalidate(commentsProvider(widget.postId));
      _toast((l) => l.commentSentForReview);
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.commentSendFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _startReply(ArticleComment comment) {
    if (!ref.read(isLoggedInProvider)) {
      _askLogin();
      return;
    }
    setState(() => _replyTo = comment);
    _focus.requestFocus();
  }

  void _askLogin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _vote(ArticleComment comment, int value) async {
    if (!ref.read(isLoggedInProvider)) {
      _toast((l) => l.loginToRate);
      return;
    }
    final current = _voted[comment.id] ?? comment;
    // Tapping the same reaction again removes it.
    final next = current.myVote == value ? 0 : value;
    setState(() => _voted[comment.id] = current.withVote(next));
    try {
      final saved = await ref.read(apiProvider).voteComment(
            commentId: comment.id,
            value: next,
          );
      if (mounted) {
        setState(() => _voted[comment.id] = saved);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _voted[comment.id] = current);
      }
      _toast((l) => l.rateSaveFailed);
    }
  }

  /// Top-level comments in order, each followed by its replies.
  List<ArticleComment> _threaded(List<ArticleComment> items) {
    final ids = items.map((c) => c.id).toSet();
    final roots =
        items.where((c) => c.parent == 0 || !ids.contains(c.parent)).toList();
    final result = <ArticleComment>[];
    for (final root in roots) {
      result.add(root);
      result.addAll(items.where((c) => c.parent == root.id));
    }
    return result;
  }

  Future<void> _edit(ArticleComment comment) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _EditCommentDialog(initial: comment.content),
    );
    if (text == null || text.trim().isEmpty || text.trim() == comment.content) {
      return;
    }
    try {
      await ref.read(apiProvider).updateComment(
            commentId: comment.id,
            content: text.trim(),
          );
      ref.invalidate(commentsProvider(widget.postId));
      _toast((l) => l.commentEdited);
    } catch (_) {
      _toast((l) => l.commentEditFailed);
    }
  }

  Future<void> _delete(ArticleComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteCommentQuestion),
        content: Text(context.l10n.cannotUndo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await ref.read(apiProvider).deleteComment(comment.id);
      ref.invalidate(commentsProvider(widget.postId));
      _toast((l) => l.commentDeleted);
    } catch (_) {
      _toast((l) => l.commentDeleteFailed);
    }
  }

  Future<void> _report(ArticleComment comment) async {
    final result = await showDialog<({String reason, String details})>(
      context: context,
      builder: (_) => const _ReportCommentDialog(),
    );
    if (result == null) {
      return;
    }
    try {
      await ref.read(moderationProvider.notifier).report(
            comment,
            reason: result.reason,
            details: result.details,
          );
      _toast((l) => l.reportSent);
    } catch (_) {
      _toast((l) => l.reportSendFailed);
    }
  }

  Future<void> _block(ArticleComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.blockUserQuestion(comment.author)),
        content: Text(context.l10n.blockUserExplain),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.block),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(moderationProvider.notifier).block(comment);
    _toast((l) => l.userBlocked);
  }

  @override
  Widget build(BuildContext context) {
    final comments = ref.watch(commentsProvider(widget.postId));
    final loggedIn = ref.watch(isLoggedInProvider);
    final me = ref.watch(authControllerProvider).valueOrNull;
    final moderation = ref.watch(moderationProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.comments,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        if (!loggedIn)
          SizedBox(
            width: double.infinity,
            child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.loginToLeaveComment,
                    style: const TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                    },
                    child: Text(context.l10n.login),
                  ),
                ],
              ),
            ),
          ))
        else ...[
          if (_replyTo != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InputChip(
                avatar: const Icon(Icons.reply, size: 18),
                label: Text(context.l10n.replyTo(_replyTo!.author)),
                onDeleted: () => setState(() => _replyTo = null),
                deleteButtonTooltipMessage: context.l10n.cancelReply,
              ),
            ),
          TextField(
            controller: _controller,
            focusNode: _focus,
            minLines: 2,
            maxLines: 5,
            style: const TextStyle(fontSize: 17),
            decoration: InputDecoration(
              hintText: _replyTo == null
                  ? context.l10n.yourComment
                  : context.l10n.yourReply,
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.send),
            ),
          ),
        ],
        const SizedBox(height: 16),
        comments.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) =>
              Text(context.l10n.commentsLoadFailed),
          data: (all) {
            final items = _threaded(all
                .map((c) => _voted[c.id] ?? c)
                .where(
                  (comment) =>
                      !moderation.hiddenCommentIds.contains(comment.id) &&
                      !moderation.isBlocked(comment.authorId),
                )
                .toList());
            if (items.isEmpty) {
              return Text(
                context.l10n.noComments,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              );
            }

            return Column(
              children: items
                  .map(
                    (comment) => _CommentTile(
                      comment: comment,
                      isOwn: me != null &&
                          comment.authorId != 0 &&
                          comment.authorId == me.id,
                      onEdit: () => _edit(comment),
                      onDelete: () => _delete(comment),
                      onReport: () => _report(comment),
                      onBlock: () => _block(comment),
                      onReply: () => _startReply(comment),
                      onLike: () => _vote(comment, 1),
                      onDislike: () => _vote(comment, -1),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.isOwn,
    required this.onEdit,
    required this.onDelete,
    required this.onReport,
    required this.onBlock,
    required this.onReply,
    required this.onLike,
    required this.onDislike,
  });

  final VoidCallback onReply;
  final VoidCallback onLike;
  final VoidCallback onDislike;
  final ArticleComment comment;
  final bool isOwn;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReport;
  final VoidCallback onBlock;

  @override
  Widget build(BuildContext context) {
    final soft = Theme.of(context).colorScheme.onSurfaceVariant;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFF8DBEDB) : const Color(0xFF154287);
    final down = isDark ? const Color(0xFFF0A58C) : const Color(0xFFB3401A);
    final isReply = comment.parent > 0;

    Widget reaction({
      required IconData icon,
      required IconData activeIcon,
      required bool active,
      required int count,
      required Color activeColor,
      required String label,
      required VoidCallback onTap,
    }) {
      return TextButton.icon(
        onPressed: comment.isPending ? null : onTap,
        style: TextButton.styleFrom(
          foregroundColor: active ? activeColor : soft,
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        icon: Icon(active ? activeIcon : icon, size: 19, semanticLabel: label),
        label: Text(
          '$count',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(left: isReply ? 24 : 0, bottom: 12),
      padding: EdgeInsets.only(left: isReply ? 12 : 0),
      decoration: isReply
          ? BoxDecoration(
              border: Border(
                left: BorderSide(color: soft.withValues(alpha: 0.35), width: 2),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  comment.author,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Text(
                comment.dateDisplay,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: soft,
                    ),
              ),
              PopupMenuButton<String>(
                tooltip: context.l10n.actions,
                icon: Icon(Icons.more_vert, color: soft),
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                    case 'delete':
                      onDelete();
                    case 'report':
                      onReport();
                    case 'block':
                      onBlock();
                  }
                },
                itemBuilder: (context) => isOwn
                    ? [
                        PopupMenuItem<String>(
                          value: 'edit',
                          child: Text(context.l10n.edit),
                        ),
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Text(context.l10n.delete),
                        ),
                      ]
                    : [
                        PopupMenuItem<String>(
                          value: 'report',
                          child: ListTile(
                            leading: const Icon(Icons.flag_outlined),
                            title: Text(context.l10n.report),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        if (comment.authorId != 0)
                          PopupMenuItem<String>(
                            value: 'block',
                            child: ListTile(
                              leading: Icon(
                                Icons.block,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              title: Text(
                                context.l10n.blockUser,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                      ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            comment.content,
            style: const TextStyle(fontSize: 17, height: 1.4),
          ),
          if (comment.isPending)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                context.l10n.pendingReview,
                style: TextStyle(fontSize: 13, color: soft),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  reaction(
                    icon: Icons.thumb_up_outlined,
                    activeIcon: Icons.thumb_up,
                    active: comment.myVote == 1,
                    count: comment.likes,
                    activeColor: accent,
                    label: context.l10n.like,
                    onTap: onLike,
                  ),
                  reaction(
                    icon: Icons.thumb_down_outlined,
                    activeIcon: Icons.thumb_down,
                    active: comment.myVote == -1,
                    count: comment.dislikes,
                    activeColor: down,
                    label: context.l10n.dislike,
                    onTap: onDislike,
                  ),
                  TextButton(
                    onPressed: onReply,
                    style: TextButton.styleFrom(
                      foregroundColor: accent,
                      minimumSize: const Size(48, 40),
                    ),
                    child: Text(
                      context.l10n.reply,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EditCommentDialog extends StatefulWidget {
  const _EditCommentDialog({required this.initial});

  final String initial;

  @override
  State<_EditCommentDialog> createState() => _EditCommentDialogState();
}

class _EditCommentDialogState extends State<_EditCommentDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.editComment),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 3,
        maxLines: 6,
        style: const TextStyle(fontSize: 17),
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}

class _ReportCommentDialog extends StatefulWidget {
  const _ReportCommentDialog();

  @override
  State<_ReportCommentDialog> createState() => _ReportCommentDialogState();
}

class _ReportCommentDialogState extends State<_ReportCommentDialog> {
  final _details = TextEditingController();
  String _reason = reportReasons.first;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.reportComment),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RadioGroup<String>(
              groupValue: _reason,
              onChanged: (value) {
                if (value != null) setState(() => _reason = value);
              },
              child: Column(
                children: [
                  for (final reason in reportReasons)
                    RadioListTile<String>(
                      value: reason,
                      title: Text(reportReasonLabel(context.l10n, reason)),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _details,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: context.l10n.reportDetailsLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.reportExplain,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            (reason: _reason, details: _details.text),
          ),
          child: Text(context.l10n.send),
        ),
      ],
    );
  }
}
