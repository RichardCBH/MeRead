import 'package:get/get.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/helpers/prefs_helper.dart';

class BlockRuleController extends GetxController {
  final RxList<BlockRuleLayer> layers = PrefsHelper.blockRules.obs;

  void addWord(int layer, String value, {required bool isWhitelist}) {
    final String word = value.trim();
    final List<String> words = _words(layer, isWhitelist);
    if (word.isEmpty || words.contains(word)) return;
    _save(layer, [...words, word], isWhitelist);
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
