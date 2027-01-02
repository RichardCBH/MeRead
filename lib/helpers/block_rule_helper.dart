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
}

/// Decides whether posts are blocked by the given layers.
class BlockRuleMatcher {
  final List<_LayerPatterns> _layers;

  BlockRuleMatcher(List<BlockRuleLayer> layers)
      : _layers = layers.map(_LayerPatterns.new).toList();

  /// Whether any post can be blocked at all.
  bool get canBlock => _layers.any((layer) => layer.blacklist.isNotEmpty);

  /// Walk down the layers and decide whether the post with [title] is blocked.
  ///
  /// A blacklist hit blocks the post, unless the whitelist of the same layer
  /// hits too. Every other post goes to the next layer and passes after the
  /// last one, so a whitelist does not protect from the blacklists of other
  /// layers.
  bool isBlocked(String title) {
    if (!canBlock) return false;
    final String text = KeywordHelper.searchText(title);
    bool hit(RegExp pattern) => pattern.hasMatch(text);
    for (final _LayerPatterns layer in _layers) {
      if (layer.whitelist.any(hit)) continue;
      if (layer.blacklist.any(hit)) return true;
    }
    return false;
  }
}

class _LayerPatterns {
  final List<RegExp> whitelist;
  final List<RegExp> blacklist;

  _LayerPatterns(BlockRuleLayer layer)
      : whitelist = _compile(layer.whitelist),
        blacklist = _compile(layer.blacklist);

  static List<RegExp> _compile(List<String> words) => words
      .expand(KeywordHelper.split)
      .map(KeywordHelper.pattern)
      .whereType<RegExp>()
      .toList();
}
