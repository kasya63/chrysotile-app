import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:chrysotile_app/core/models/auth_models.dart';
import 'package:chrysotile_app/core/storage/moderation_store.dart';
import 'package:chrysotile_app/features/auth/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reasons offered in the "Пожаловаться" dialog.
const reportReasons = [
  'Оскорбления или травля',
  'Спам или реклама',
  'Недостоверная информация',
  'Другое',
];

/// Reasons go to the editors in Russian; the dialog shows them in the
/// interface language.
String reportReasonLabel(AppLocalizations l, String reason) {
  return switch (reportReasons.indexOf(reason)) {
    0 => l.reportReasonAbuse,
    1 => l.reportReasonSpam,
    2 => l.reportReasonFalse,
    3 => l.reportReasonOther,
    _ => reason,
  };
}

final moderationStoreProvider = Provider<ModerationStore>((ref) {
  return ModerationStore();
});

class ModerationNotifier extends StateNotifier<ModerationData> {
  ModerationNotifier(this._ref) : super(const ModerationData()) {
    _load();
  }

  final Ref _ref;

  ModerationStore get _store => _ref.read(moderationStoreProvider);

  Future<void> _load() async {
    try {
      final data = await _store.load();
      if (mounted) state = data;
    } catch (_) {
      // Corrupt or missing prefs: start empty rather than crash.
    }
  }

  Future<void> _persist(ModerationData data) async {
    state = data;
    await _store.save(data);
  }

  /// Hides [comment] locally and sends a report to the editors.
  /// Throws if the report could not be delivered; the comment stays hidden.
  Future<void> report(
    ArticleComment comment, {
    required String reason,
    String details = '',
  }) async {
    await _persist(
      state.copyWith(
        hiddenCommentIds: {...state.hiddenCommentIds, comment.id},
      ),
    );
    await _notifyEditors(
      subject: 'Жалоба на комментарий',
      lines: [
        'Причина: $reason',
        if (details.trim().isNotEmpty) 'Пояснение: ${details.trim()}',
        ..._commentLines(comment),
      ],
    );
  }

  /// Blocks the author of [comment]: all their comments are hidden locally,
  /// and the editors are notified. The block is kept even if the notice fails.
  Future<void> block(ArticleComment comment) async {
    if (comment.authorId == 0 || state.isBlocked(comment.authorId)) {
      return;
    }
    await _persist(
      state.copyWith(
        blockedUsers: [
          ...state.blockedUsers,
          BlockedUser(id: comment.authorId, name: comment.author),
        ],
      ),
    );
    try {
      await _notifyEditors(
        subject: 'Пользователь заблокирован читателем',
        lines: _commentLines(comment),
      );
    } catch (_) {
      // Blocking is local; a failed notice must not undo it.
    }
  }

  Future<void> unblock(int authorId) async {
    await _persist(
      state.copyWith(
        blockedUsers:
            state.blockedUsers.where((user) => user.id != authorId).toList(),
      ),
    );
  }

  List<String> _commentLines(ArticleComment comment) => [
        'ID комментария: ${comment.id}',
        'ID материала: ${comment.postId}',
        'Автор: ${comment.author} (ID ${comment.authorId})',
        'Текст комментария: ${comment.content}',
      ];

  Future<void> _notifyEditors({
    required String subject,
    required List<String> lines,
  }) async {
    final me = _ref.read(authControllerProvider).valueOrNull;
    final reporter = me == null
        ? 'Отправитель: гость (без аккаунта)'
        : 'Отправитель: ${me.displayName} (ID ${me.id})';
    await _ref.read(apiProvider).submitContact(
          name: me?.displayName.isNotEmpty == true
              ? me!.displayName
              : 'Читатель приложения',
          email: me?.email.isNotEmpty == true ? me!.email : null,
          phone: 'не указан',
          message: [
            '[$subject — из мобильного приложения]',
            ...lines,
            reporter,
          ].join('\n'),
          consent: true,
        );
  }
}

final moderationProvider =
    StateNotifierProvider<ModerationNotifier, ModerationData>((ref) {
  return ModerationNotifier(ref);
});
