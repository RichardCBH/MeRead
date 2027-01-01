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
      BlockRuleHelper.isBlocked(title: title, content: content, layers: layers);

  group('BlockRuleHelper.isBlocked', () {
    final cases = <String, bool>{
      '无关文章': false,
      // Layer 1
      '白1': false,
      '白1 黑1 黑2 黑3': false,
      '黑1': false,
      '黑2 黑3': false,
      // Layer 2
      '黑1 白2 黑2 黑3': false,
      '黑1 黑2': false,
      '黑1 黑3': false,
      // Layer 3
      '黑1 黑2 白3 黑3': false,
      '黑1 黑2 黑3': true,
    };
    cases.forEach((title, expected) {
      test('"$title" -> ${expected ? 'blocked' : 'passed'}', () {
        expect(blocked(title), expected);
      });
    });

    test('matches title and content together', () {
      expect(blocked('黑1', content: '<p>黑2 黑3</p>'), isTrue);
      expect(blocked('黑1 黑2 黑3', content: '<p>白1</p>'), isFalse);
    });

    test('passes everything without keywords', () {
      expect(
        BlockRuleHelper.isBlocked(
          title: '黑1',
          content: '',
          layers: List.filled(3, const BlockRuleLayer()),
        ),
        isFalse,
      );
    });
  });

  group('PrefsHelper block rules', () {
    test('moves the old block list into every blacklist once', () async {
      SharedPreferences.setMockInitialValues({
        'blockList': ['广告', '', '广告', '推广'],
      });
      await PrefsHelper.init();

      for (final layer in PrefsHelper.blockRules) {
        expect(layer.whitelist, isEmpty);
        expect(layer.blacklist, ['广告', '推广']);
      }
      expect(
        BlockRuleHelper.isBlocked(
          title: '一条广告',
          content: '',
          layers: PrefsHelper.blockRules,
        ),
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
