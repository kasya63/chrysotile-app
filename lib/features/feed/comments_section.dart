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

  void _toast(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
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
      _toast('Комментарий отправлен — он появится после проверки редакцией');
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Не удалось отправить комментарий');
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
      _toast('Войдите, чтобы оценивать комментарии');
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
      _toast('Не удалось сохранить оценку');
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
      _toast('Комментарий изменён');
    } catch (_) {
      _toast('Не удалось изменить комментарий');
    }
  }

  Future<void> _delete(ArticleComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить комментарий?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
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
      _toast('Комментарий удалён');
    } catch (_) {
      _toast('Не удалось удалить комментарий');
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
      _toast('Жалоба отправлена, редакция рассмотрит её в течение 24 часов');
    } catch (_) {
      _toast(
        'Комментарий скрыт, но жалобу отправить не удалось. '
        'Попробуйте позже или напишите в «Обратную связь».',
      );
    }
  }

  Future<void> _block(ArticleComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Заблокировать ${comment.author}?'),
        content: const Text(
          'Вы больше не увидите комментарии этого пользователя. '
          'Редакция получит уведомление и проверит его комментарии. '
          'Разблокировать можно в «Ещё» → «Заблокированные пользователи».',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Заблокировать'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(moderationProvider.notifier).block(comment);
    _toast('Пользователь заблокирован');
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
          'Комментарии',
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
                  const Text(
                    'Чтобы оставить комментарий, войдите в аккаунт.',
                    style: TextStyle(fontSize: 17),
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
                    child: const Text('Войти'),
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
                label: Text('Ответ для ${_replyTo!.author}'),
                onDeleted: () => setState(() => _replyTo = null),
                deleteButtonTooltipMessage: 'Отменить ответ',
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
                  ? 'Ваш комментарий…'
                  : 'Ваш ответ…',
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
                  : const Text('Отправить'),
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
              const Text('Не удалось загрузить комментарии'),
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
                'Пока нет комментариев',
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
                tooltip: 'Действия',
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
                    ? const [
                        PopupMenuItem<String>(
                          value: 'edit',
                          child: Text('Редактировать'),
                        ),
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Text('Удалить'),
                        ),
                      ]
                    : [
                        const PopupMenuItem<String>(
                          value: 'report',
                          child: ListTile(
                            leading: Icon(Icons.flag_outlined),
                            title: Text('Пожаловаться'),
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
                                'Заблокировать пользователя',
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
                'На проверке у редакции',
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
                    label: 'Нравится',
                    onTap: onLike,
                  ),
                  reaction(
                    icon: Icons.thumb_down_outlined,
                    activeIcon: Icons.thumb_down,
                    active: comment.myVote == -1,
                    count: comment.dislikes,
                    activeColor: down,
                    label: 'Не нравится',
                    onTap: onDislike,
                  ),
                  TextButton(
                    onPressed: onReply,
                    style: TextButton.styleFrom(
                      foregroundColor: accent,
                      minimumSize: const Size(48, 40),
                    ),
                    child: const Text(
                      'Ответить',
                      style: TextStyle(fontWeight: FontWeight.w800),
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
      title: const Text('Редактировать комментарий'),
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
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Сохранить'),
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
      title: const Text('Пожаловаться на комментарий'),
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
                      title: Text(reason),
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
              decoration: const InputDecoration(
                labelText: 'Комментарий (необязательно)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Комментарий будет скрыт у вас. Редакция рассмотрит жалобу '
              'в течение 24 часов.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            (reason: _reason, details: _details.text),
          ),
          child: const Text('Отправить'),
        ),
      ],
    );
  }
}
