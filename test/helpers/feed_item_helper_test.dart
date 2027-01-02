import 'package:flutter_test/flutter_test.dart';
import 'package:meread/helpers/feed_item_helper.dart';
import 'package:meread/models/post.dart';

final DateTime _now = DateTime.now();

String _hoursAgo(int hours) =>
    _now.subtract(Duration(hours: hours)).toUtc().toIso8601String();

FeedItem _item(String title, int? hoursAgo, {String? link}) => FeedItem(
      title: title,
      link: link ?? 'https://example.com/$title',
      content: 'new',
      date: hoursAgo == null ? null : _hoursAgo(hoursAgo),
    );

Post _saved(String title, int hoursAgo, {String? link}) => Post(
      id: 1,
      title: title,
      link: link ?? 'https://example.com/$title',
      content: 'old',
      pubDate: DateTime.parse(_hoursAgo(hoursAgo)).toLocal(),
      read: true,
      favorite: true,
      fullText: false,
    );

List<Post> _merge(
  List<FeedItem> items, [
  List<Post> saved = const [],
  String blocked = '广告',
]) =>
    FeedItemHelper.merge(items, saved, isBlocked: (t) => t.contains(blocked));

Iterable<String> _titles(List<Post> posts) => posts.map((p) => p.title);

void main() {
  group('merge', () {
    test('finds new items below an old one and older than the saved ones', () {
      final posts = _merge(
        [_item('置顶', 60), _item('新', 1), _item('已存', 3), _item('补发', 5)],
        [_saved('置顶', 60), _saved('已存', 3)],
      );
      expect(_titles(posts), ['新', '补发']);
    });

    test('is not misled by a saved post from the future', () {
      expect(
        _titles(_merge([_item('新', 1)], [_saved('预告', -48)])),
        ['新'],
      );
    });

    test('leaves out old and blocked items', () {
      final items = [_item('新', 71), _item('旧', 73), _item('广告', 1)];
      expect(_titles(_merge(items)), ['新']);
      expect(_titles(_merge(items, [], '无')), ['新', '广告']);
    });

    test('saves an item without a date only once', () {
      final posts = _merge([_item('无时间', null)]);
      expect(posts.single.pubDate.isBefore(_now), isFalse);
      expect(_merge([_item('无时间', null)], posts), isEmpty);
    });

    test('updates a saved post that changed in the feed', () {
      const link = 'https://example.com/1';
      final saved = _saved('旧标题', 5, link: link);
      final posts = _merge([_item('新标题', 1, link: '$link ')], [saved]);

      expect(posts, [same(saved)]);
      expect(saved.title, '新标题');
      expect(saved.content, 'new');
      expect(
          saved.pubDate.isAtSameMomentAs(DateTime.parse(_hoursAgo(1))), isTrue);
      expect([saved.id, saved.read, saved.favorite], [1, true, true]);
      expect(_merge([_item('新标题', 1, link: link)], [saved]), isEmpty);
    });

    test('tells items with the same link apart by their titles', () {
      const link = 'https://example.com';
      final items = [
        _item('甲', 1, link: link),
        _item('乙', 2, link: link),
        _item('乙', 2, link: link),
      ];
      final posts = _merge(items);
      expect(_titles(posts), ['甲', '乙']);
      expect(_merge(items, posts), isEmpty);
    });
  });

  group('parse', () {
    test('reads RSS and skips only the broken items', () {
      final items = FeedItemHelper.parse('''
<rss version="2.0"><channel><title>t</title>
<item><link>https://example.com/1</link></item>
<item><title>没有链接</title></item>
<item><title><![CDATA[ AI & 手机 ]]></title>
<link> https://example.com/2 </link></item>
</channel></rss>''');
      expect(items.single.title, 'AI & 手机');
      expect(items.single.link, 'https://example.com/2');
      expect(items.single.content, '');
    });

    test('reads Atom entries that only have a summary', () {
      final items = FeedItemHelper.parse('''
<feed xmlns="http://www.w3.org/2005/Atom"><title>t</title>
<entry><title>甲</title><link href="https://example.com/1"/>
<updated>2027-01-01T00:00:00Z</updated><summary>摘要</summary></entry>
</feed>''');
      expect(items.single.title, '甲');
      expect(items.single.content, '摘要');
      expect(items.single.date, '2027-01-01T00:00:00Z');
    });
  });
}
