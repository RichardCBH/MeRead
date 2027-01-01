import 'package:flutter_test/flutter_test.dart';
import 'package:meread/helpers/date_helper.dart';
import 'package:meread/models/post.dart';

Post _post(String link, DateTime pubDate) => Post(
      title: link,
      link: link,
      content: '',
      pubDate: pubDate,
      read: false,
      favorite: false,
      fullText: false,
    );

void main() {
  group('DateHelper.parse', () {
    final expected = DateTime.utc(2027, 1, 1, 7);
    for (final value in [
      'Fri, 01 Jan 2027 07:00:00 GMT',
      'Fri, 1 Jan 2027 07:00 UT',
      '01 Jan 2027 07:00:00 Z',
      'Fri, 01 Jan 2027 15:00:00 +0800',
      'Fri, 01 Jan 2027 15:00:00 +08:00',
      'Fri, 01 Jan 2027 02:00:00 EST',
      'Fri, 01 Jan 2027 03:30:00 -0330',
      '2027-01-01T07:00:00Z',
      '2027-01-01T15:00:00+08:00',
      '2027-01-01 15:00:00  +0800',
    ]) {
      test(value, () {
        final date = DateHelper.parse(value)!;
        expect(date.isAtSameMomentAs(expected), isTrue, reason: '$date');
        expect(date.isUtc, isFalse);
      });
    }

    test('takes a date without a zone as local time', () {
      expect(
        DateHelper.parse('Fri, 01 Jan 2027 07:00:00'),
        DateTime(2027, 1, 1, 7),
      );
    });

    test('returns null for anything else', () {
      expect(DateHelper.parse(null), isNull);
      expect(DateHelper.parse('yesterday'), isNull);
      expect(DateHelper.parse('Fri, 01 Foo 2027 07:00:00 GMT'), isNull);
    });
  });

  group('DateHelper.correctSavedPosts', () {
    // +0545 is the zone of no machine that runs these tests.
    const raw = 'Fri, 01 Jan 2027 12:45:00 +0545';
    final wrong = DateTime(2027, 1, 1, 12, 45);
    final right = DateTime.utc(2027, 1, 1, 7).toLocal();
    final shift = right.difference(wrong);

    test('moves every post of the feed, and only once', () {
      final old = DateTime(2026, 12, 20, 8);
      final posts = [_post('a', wrong), _post('gone', old)];

      expect(DateHelper.correctSavedPosts(posts, {'a': raw}), posts);
      expect(posts[0].pubDate.isAtSameMomentAs(right), isTrue);
      expect(posts[1].pubDate, old.add(shift));
      expect(DateHelper.correctSavedPosts(posts, {'a': raw}), isEmpty);
    });

    test('leaves correct posts alone', () {
      final posts = [_post('a', right), _post('b', DateTime(2027))];
      expect(
        DateHelper.correctSavedPosts(posts, {
          'a': raw,
          'b': '2026-12-31T10:00:00Z',
        }),
        isEmpty,
      );
    });
  });
}
