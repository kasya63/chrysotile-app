class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.nicename,
    this.firstName = '',
    this.lastName = '',
    this.nickname = '',
    this.avatarUrl = '',
    this.hasPassword = true,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as int? ?? 0,
      email: json['email'] as String? ?? json['user_email'] as String? ?? '',
      displayName: json['display_name'] as String? ??
          json['user_display_name'] as String? ??
          '',
      nicename:
          json['nicename'] as String? ?? json['user_nicename'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      nickname: json['nickname'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
      hasPassword: json['has_password'] as bool? ?? true,
    );
  }

  final int id;
  final String email;
  final String displayName;
  final String nicename;
  final String firstName;
  final String lastName;
  final String nickname;
  final String avatarUrl;

  /// False for accounts made by Apple/Google sign-in: deleting such an
  /// account needs no password.
  final bool hasPassword;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'display_name': displayName,
        'nicename': nicename,
        'first_name': firstName,
        'last_name': lastName,
        'nickname': nickname,
        'avatar_url': avatarUrl,
        'has_password': hasPassword,
      };
}

class AuthSession {
  const AuthSession({
    required this.token,
    required this.user,
  });

  final String token;
  final AuthUser user;
}

class ArticleComment {
  const ArticleComment({
    required this.id,
    required this.postId,
    required this.parent,
    required this.author,
    required this.authorId,
    required this.content,
    required this.date,
    required this.dateDisplay,
    required this.status,
    this.likes = 0,
    this.dislikes = 0,
    this.myVote = 0,
  });

  factory ArticleComment.fromJson(Map<String, dynamic> json) {
    return ArticleComment(
      id: json['id'] as int? ?? 0,
      postId: json['post_id'] as int? ?? 0,
      parent: json['parent'] as int? ?? 0,
      author: json['author'] as String? ?? '',
      authorId: json['author_id'] as int? ?? 0,
      content: json['content'] as String? ?? '',
      date: json['date'] as String? ?? '',
      dateDisplay: json['date_display'] as String? ?? '',
      status: json['status'] as String? ?? 'approved',
      likes: json['likes'] as int? ?? 0,
      dislikes: json['dislikes'] as int? ?? 0,
      myVote: json['my_vote'] as int? ?? 0,
    );
  }

  ArticleComment withVote(int vote) {
    var l = likes - (myVote == 1 ? 1 : 0) + (vote == 1 ? 1 : 0);
    var d = dislikes - (myVote == -1 ? 1 : 0) + (vote == -1 ? 1 : 0);
    return ArticleComment(
      id: id,
      postId: postId,
      parent: parent,
      author: author,
      authorId: authorId,
      content: content,
      date: date,
      dateDisplay: dateDisplay,
      status: status,
      likes: l < 0 ? 0 : l,
      dislikes: d < 0 ? 0 : d,
      myVote: vote,
    );
  }

  final int id;
  final int postId;
  final int parent;
  final String author;
  final int authorId;
  final String content;
  final String date;
  final String dateDisplay;
  final String status;
  final int likes;
  final int dislikes;

  /// 1 — liked, -1 — disliked, 0 — no vote by the current user.
  final int myVote;

  bool get isPending => status == 'pending';
}
