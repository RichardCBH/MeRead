import 'package:flutter_test/flutter_test.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/helpers/keyword_helper.dart';

bool _find(String keyword, String title) =>
    KeywordHelper.pattern(keyword)?.hasMatch(KeywordHelper.searchText(title)) ??
    false;

void main() {
  group('finds', () {
    final cases = <List<String>>[
      // Chinese
      ['广告', '这是一条广告'],
      ['半导体出口', '韩国 12 月半导体出口首破 700 亿美元'],
      ['苹果', '苹 果发布会'],
      ['中国', '&#20013;&#22269;'],
      ['苹果', '苹<b>果</b>发布会'],
      ['苹果', '价格 < 100 的苹果'],
      ['广告', '广\u200B告'],
      // English
      ['ai', 'AI 来了'],
      ['AI', 'ai news'],
      ['iphone', '新款iPhone发布'],
      ['OpenAI', 'openai'],
      ['machine learning', 'Machine  Learning'],
      ['C++', '学习 c++ 语言'],
      // Mixed
      ['AI手机', '首款 ai 手机'],
      ['AI 手机', '首款AI手机'],
      ['12月', '韩国 12 月出口'],
      ['ＡＩ手机', 'AI手机'],
      ['ai', 'ＡＩ手机'],
      ['iPhone17发布', 'IPHONE17 发布'],
      ['手机AI', '<span>手机</span> <i>Ai</i>'],
    ];
    for (final pair in cases) {
      final keyword = pair[0];
      final text = pair[1];
      test('"$keyword" in "$text"', () {
        expect(_find(keyword, text), isTrue);
      });
    }
  });

  group('does not find', () {
    final cases = <List<String>>[
      ['AI', 'He said again'],
      ['1月', '11月'],
      ['苹果', '香蕉'],
      ['', '任何文章'],
    ];
    for (final pair in cases) {
      final keyword = pair[0];
      final text = pair[1];
      test('"$keyword" in "$text"', () {
        expect(_find(keyword, text), isFalse);
      });
    }
  });

  test('keeps the rest of a title that looks like HTML', () {
    expect(_find('标签', 'Vue 的 <script> 标签'), isTrue);
  });

  test('splits several keywords', () {
    expect(KeywordHelper.split(' 广告，促销、AI 手机, ,推广;特价 '),
        ['广告', '促销', 'AI 手机', '推广', '特价']);
  });

  test('block rules use the same matching in every layer', () {
    const layers = [
      BlockRuleLayer(whitelist: ['苹果'], blacklist: ['AI手机，平板']),
      BlockRuleLayer(whitelist: ['官方'], blacklist: ['SALE']),
      BlockRuleLayer(whitelist: ['评测'], blacklist: ['12月']),
    ];
    bool blocked(String title) => BlockRuleMatcher(layers).isBlocked(title);
    expect(blocked('首款 ai 手机'), isTrue);
    expect(blocked('平板'), isTrue);
    expect(blocked('Sale'), isTrue);
    expect(blocked('截止 12 月'), isTrue);
    expect(blocked('苹 果 ai 手机'), isFalse);
    expect(blocked('官 方 Sale'), isFalse);
    expect(blocked('评测：截止 12 月'), isFalse);
    expect(blocked('截止 11 月'), isFalse);
  });
}
