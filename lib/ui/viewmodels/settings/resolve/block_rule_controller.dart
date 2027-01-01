import 'package:get/get.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/helpers/keyword_helper.dart';
import 'package:meread/helpers/prefs_helper.dart';

class BlockRuleController extends GetxController {
  final RxList<BlockRuleLayer> layers = PrefsHelper.blockRules.obs;

  /// Posts are only blocked when every layer has a blacklist to hit.
  bool get isIncomplete =>
      layers.any((layer) => layer.blacklist.isNotEmpty) &&
      layers.any((layer) => layer.blacklist.isEmpty);

  /// Add one keyword, or several that are separated by commas.
  void addWord(int layer, String value, {required bool isWhitelist}) {
    final List<String> words = [..._words(layer, isWhitelist)];
    final Set<String> known = words.map(KeywordHelper.normalize).toSet();
    final List<String> added = KeywordHelper.split(value)
        .where((word) => known.add(KeywordHelper.normalize(word)))
        .toList();
    if (added.isEmpty) return;
    _save(layer, [...words, ...added], isWhitelist);
  }

  void removeWord(int layer, String word, {required bool isWhitelist}) {
    final List<String> words = _words(layer, isWhitelist);
    _save(layer, words.where((w) => w != word).toList(), isWhitelist);
  }

  List<String> _words(int layer, bool isWhitelist) =>
      isWhitelist ? layers[layer].whitelist : layers[layer].blacklist;

  void _save(int layer, List<String> words, bool isWhitelist) {
    if (isWhitelist) {
      PrefsHelper.setBlockWhitelist(layer, words);
    } else {
      PrefsHelper.setBlockBlacklist(layer, words);
    }
    layers[layer] = BlockRuleLayer(
      whitelist: isWhitelist ? words : layers[layer].whitelist,
      blacklist: isWhitelist ? layers[layer].blacklist : words,
    );
  }
}
