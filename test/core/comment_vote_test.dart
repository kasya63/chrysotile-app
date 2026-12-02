import 'package:chrysotile_app/core/models/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

ArticleComment _c({int likes = 0, int dislikes = 0, int myVote = 0}) =>
    ArticleComment(
      id: 1,
      postId: 1,
      parent: 0,
      author: 'А',
      authorId: 2,
      content: 'x',
      date: '',
      dateDisplay: '',
      status: 'approved',
      likes: likes,
      dislikes: dislikes,
      myVote: myVote,
    );

void main() {
  test('like adds one', () {
    final c = _c(likes: 3).withVote(1);
    expect([c.likes, c.dislikes, c.myVote], [4, 0, 1]);
  });

  test('switching like to dislike moves the vote', () {
    final c = _c(likes: 4, dislikes: 1, myVote: 1).withVote(-1);
    expect([c.likes, c.dislikes, c.myVote], [3, 2, -1]);
  });

  test('removing a vote', () {
    final c = _c(likes: 4, myVote: 1).withVote(0);
    expect([c.likes, c.dislikes, c.myVote], [3, 0, 0]);
  });

  test('server fields are parsed', () {
    final c = ArticleComment.fromJson(
      {'id': 5, 'likes': 7, 'dislikes': 2, 'my_vote': -1},
    );
    expect([c.likes, c.dislikes, c.myVote], [7, 2, -1]);
  });
}
