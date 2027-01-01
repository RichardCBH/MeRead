import 'package:flutter_test/flutter_test.dart';
import 'package:meread/helpers/post_age_helper.dart';
import 'package:meread/models/post.dart';

Post _post(int id, DateTime pubDate) => Post(
      id: id,
      title: '$id',
      link: '',
      content: '',
      pubDate: pubDate,
      read: false,
      favorite: false,
      fullText: false,
    );

void main() {
  test('posts expire after 72 hours', () {
    final now = DateTime.now();
    bool expired(Duration age) => PostAgeHelper.isExpired(now.subtract(age));

    expect(expired(const Duration(hours: 71, minutes: 59)), isFalse);
    expect(expired(const Duration(hours: 72, minutes: 1)), isTrue);
    expect(expired(const Duration(hours: -1)), isFalse);
    expect(
      PostAgeHelper.isExpired(now.toUtc().subtract(const Duration(hours: 71))),
      isFalse,
    );
  });

  test('sorts the newest post to the top', () {
    final posts = [
      _post(1, DateTime(2027, 1, 1, 9)),
      _post(4, DateTime(2027, 1, 1, 12)),
      _post(2, DateTime(2027, 1, 2)),
      _post(3, DateTime(2027, 1, 1, 12)),
    ];
    PostAgeHelper.sortNewestFirst(posts);
    expect(posts.map((p) => p.id), [2, 3, 4, 1]);
  });
}
