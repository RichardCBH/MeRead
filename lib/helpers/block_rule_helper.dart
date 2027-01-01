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

  /// Walk down the layers and decide whether a post is blocked.
  ///
  /// In every layer the whitelist is checked first and lets the post through
  /// immediately. Only a blacklist hit leads to the next layer, and a post that
  /// hits neither list passes. A layer without a blacklist has nothing to
  /// decide beyond its whitelist and is skipped. So a post is blocked when it
  /// hits every blacklist that is filled in.
  bool isBlocked({required String title, required String content}) {
    if (!canBlock) return false;
    final String text = KeywordHelper.searchText(
      title: title,
      content: content,
    );
    bool hit(RegExp pattern) => pattern.hasMatch(text);
    for (final _LayerPatterns layer in _layers) {
      if (layer.whitelist.any(hit)) return false;
      if (layer.blacklist.isEmpty) continue;
      if (!layer.blacklist.any(hit)) return false;
    }
    return true;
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
