import 'package:flutter_test/flutter_test.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/helpers/post_filter.dart';
import 'package:meread/models/post.dart';

Post _post(int id, String title, {String content = ''}) => Post(
      id: id,
      title: title,
      link: '',
      content: content,
      pubDate: DateTime(2027),
      read: false,
      favorite: false,
      fullText: false,
    );

void main() {
  List<BlockRuleLayer> rules(List<String> blacklist) => [
        BlockRuleLayer(blacklist: blacklist),
        const BlockRuleLayer(),
        const BlockRuleLayer(),
      ];

  test('hides posts and shows them again when the rules change', () async {
    final filter = PostFilter();
    final posts = [_post(1, '广告'), _post(2, '新闻'), _post(3, 'AI 手机')];
    Future<List<int?>> visible(List<String> blacklist) async => [
          for (final p in await filter.visiblePosts(posts, rules(blacklist)))
            p.id,
        ];

    expect(await visible(['广告', 'ai手机']), [2]);
    expect(await visible(['广告', 'ai手机']), [2]);
    expect(await visible(['新闻']), [1, 3]);
    expect(await visible([]), [1, 2, 3]);
  });

  test('checks a post again when its content changes', () async {
    final filter = PostFilter();
    final post = _post(1, '新闻');

    expect(await filter.visiblePosts([post], rules(['广告'])), [post]);
    post.content = '<p>广告</p>';
    expect(await filter.visiblePosts([post], rules(['广告'])), isEmpty);
  });
}
