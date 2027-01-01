import 'package:flutter_test/flutter_test.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/helpers/prefs_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const layers = [
    BlockRuleLayer(whitelist: ['白1'], blacklist: ['黑1']),
    BlockRuleLayer(whitelist: ['白2'], blacklist: ['黑2']),
    BlockRuleLayer(whitelist: ['白3'], blacklist: ['黑3']),
  ];

  bool blocked(String title, {String content = ''}) =>
      BlockRuleMatcher(layers).isBlocked(title: title, content: content);

  group('BlockRuleMatcher.isBlocked', () {
    final cases = <String, bool>{
      '无关文章': false,
      // Layer 1
      '白1': false,
      '黑1': true,
      '白1 黑1 黑2 黑3': false,
      '黑1 白2 白3': true,
      // Layer 2
      '白2': false,
      '黑2': true,
      '白2 黑2 黑3': false,
      '黑2 白3': true,
      // Layer 3
      '白3': false,
      '黑3': true,
      '白3 黑3': false,
    };
    cases.forEach((title, expected) {
      test('"$title" -> ${expected ? 'blocked' : 'passed'}', () {
        expect(blocked(title), expected);
      });
    });

    test('matches title and content together', () {
      expect(blocked('文章', content: '<p>黑2</p>'), isTrue);
      expect(blocked('黑1', content: '<p>白1</p>'), isFalse);
    });

    test('passes everything without keywords', () {
      expect(
        BlockRuleMatcher(List.filled(3, const BlockRuleLayer()))
            .isBlocked(title: '黑1', content: ''),
        isFalse,
      );
    });

    test('goes on to the next layer without a blacklist', () {
      bool blockedBy(List<BlockRuleLayer> layers, String title) =>
          BlockRuleMatcher(layers).isBlocked(title: title, content: '');
      const empty = BlockRuleLayer();
      const black1 = BlockRuleLayer(blacklist: ['黑1']);
      const black3 = BlockRuleLayer(blacklist: ['黑3']);

      expect(blockedBy([black1, empty, empty], '黑1'), isTrue);
      expect(blockedBy([empty, empty, black3], '黑3'), isTrue);
      expect(blockedBy([black1, empty, black3], '黑1'), isTrue);
      expect(blockedBy([black1, empty, black3], '黑3'), isTrue);
      expect(blockedBy([black1, empty, black3], '文章'), isFalse);

      const white = BlockRuleLayer(whitelist: ['白']);
      expect(blockedBy([white, black1, empty], '黑1'), isTrue);
      expect(blockedBy([white, black1, empty], '黑1 白'), isFalse);
      expect(blockedBy([white, empty, empty], '文章'), isFalse);
    });
  });

  group('PrefsHelper block rules', () {
    test('moves the old block list into the first blacklist once', () async {
      SharedPreferences.setMockInitialValues({
        'blockList': ['广告', '', '广告', '推广'],
      });
      await PrefsHelper.init();

      final rules = PrefsHelper.blockRules;
      expect(rules.expand((l) => l.whitelist), isEmpty);
      expect(rules.map((l) => l.blacklist), [
        ['广告', '推广'],
        [],
        [],
      ]);
      expect(
        BlockRuleMatcher(rules).isBlocked(title: '一条广告', content: ''),
        isTrue,
      );

      await PrefsHelper.setBlockBlacklist(0, []);
      await PrefsHelper.init();
      expect(PrefsHelper.blockRules.first.blacklist, isEmpty);
    });

    test('keeps the lists of each layer apart', () async {
      SharedPreferences.setMockInitialValues({});
      await PrefsHelper.init();
      await PrefsHelper.setBlockWhitelist(0, ['a']);
      await PrefsHelper.setBlockBlacklist(2, ['b']);

      final rules = PrefsHelper.blockRules;
      expect(rules.map((l) => l.whitelist), [
        ['a'],
        [],
        [],
      ]);
      expect(rules.map((l) => l.blacklist), [
        [],
        [],
        ['b'],
      ]);
    });
  });
}
