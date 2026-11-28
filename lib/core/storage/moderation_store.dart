import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A comment author the user chose to block.
class BlockedUser {
  const BlockedUser({required this.id, required this.name});

  factory BlockedUser.fromJson(Map<String, dynamic> json) {
    return BlockedUser(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
    );
  }

  final int id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

/// Local moderation state: blocked authors and reported (hidden) comments.
class ModerationData {
  const ModerationData({
    this.blockedUsers = const [],
    this.hiddenCommentIds = const {},
  });

  final List<BlockedUser> blockedUsers;
  final Set<int> hiddenCommentIds;

  bool isBlocked(int authorId) =>
      authorId != 0 && blockedUsers.any((user) => user.id == authorId);

  ModerationData copyWith({
    List<BlockedUser>? blockedUsers,
    Set<int>? hiddenCommentIds,
  }) {
    return ModerationData(
      blockedUsers: blockedUsers ?? this.blockedUsers,
      hiddenCommentIds: hiddenCommentIds ?? this.hiddenCommentIds,
    );
  }
}

class ModerationStore {
  static const _blockedKey = 'chrysotile_blocked_users_v1';
  static const _hiddenKey = 'chrysotile_hidden_comments_v1';

  Future<ModerationData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final blockedRaw = prefs.getString(_blockedKey);
    final hiddenRaw = prefs.getStringList(_hiddenKey) ?? const [];
    final blocked = blockedRaw == null || blockedRaw.isEmpty
        ? <BlockedUser>[]
        : (jsonDecode(blockedRaw) as List<dynamic>)
            .map((item) => BlockedUser.fromJson(item as Map<String, dynamic>))
            .toList();
    return ModerationData(
      blockedUsers: blocked,
      hiddenCommentIds: hiddenRaw.map(int.tryParse).whereType<int>().toSet(),
    );
  }

  Future<void> save(ModerationData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _blockedKey,
      jsonEncode(data.blockedUsers.map((user) => user.toJson()).toList()),
    );
    await prefs.setStringList(
      _hiddenKey,
      data.hiddenCommentIds.map((id) => id.toString()).toList(),
    );
  }
}
