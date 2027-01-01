import 'package:meread/helpers/keyword_helper.dart';

/// One layer of the block rules.
class BlockRuleLayer {
  final List<String> whitelist;
  final List<String> blacklist;

  const BlockRuleLayer({
    this.whitelist = const [],
    this.blacklist = const [],
  });
}

class BlockRuleHelper {
  static const int layerCount = 3;

  /// Walk down the layers and decide whether a post is blocked.
  ///
  /// In every layer the whitelist is checked first and lets the post through
  /// immediately. Only a blacklist hit leads to the next layer, so a post is
  /// blocked when it hits the blacklist of every layer without hitting a
  /// whitelist on the way. A post that hits neither list passes.
  static bool isBlocked({
    required String title,
    required String content,
    required List<BlockRuleLayer> layers,
  }) {
    if (layers.isEmpty) return false;
    final String text = KeywordHelper.searchText(
      title: title,
      content: content,
    );
    bool hit(String entry) => KeywordHelper.split(entry)
        .any((word) => KeywordHelper.contains(text, word));
    for (final BlockRuleLayer layer in layers) {
      if (layer.whitelist.any(hit)) return false;
      if (!layer.blacklist.any(hit)) return false;
    }
    return true;
  }
}
