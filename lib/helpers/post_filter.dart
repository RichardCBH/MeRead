import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/models/post.dart';

/// Hides the saved posts that the block rules match.
///
/// Reading the HTML of every saved post is slow, so the work is done off the UI
/// thread and the results are kept until the rules change.
class PostFilter {
  String? _rulesKey;
  Map<String, bool> _blocked = {};

  Future<List<Post>> visiblePosts(
    List<Post> posts,
    List<BlockRuleLayer> rules,
  ) async {
    if (!BlockRuleMatcher(rules).canBlock) return posts;
    final String rulesKey = jsonEncode([
      for (final BlockRuleLayer rule in rules) [rule.whitelist, rule.blacklist],
    ]);
    if (rulesKey != _rulesKey) {
      _rulesKey = rulesKey;
      _blocked = {};
    }
    // The rules can change while the work below is running.
    final Map<String, bool> blocked = _blocked;
    final List<String> keys = posts.map(_key).toList();
    final List<int> unknown = [
      for (int i = 0; i < posts.length; i++)
        if (!blocked.containsKey(keys[i])) i,
    ];
    if (unknown.isNotEmpty) {
      final List<bool> results = await compute(
        _match,
        _MatchRequest(rules, [
          for (final int i in unknown) [posts[i].title, posts[i].content],
        ]),
      );
      for (int i = 0; i < unknown.length; i++) {
        blocked[keys[unknown[i]]] = results[i];
      }
    }
    return [
      for (int i = 0; i < posts.length; i++)
        if (!blocked[keys[i]]!) posts[i],
    ];
  }

  /// Fetching the full text changes the content of a post.
  static String _key(Post post) =>
      '${post.id}:${Object.hash(post.title, post.content)}';

  static List<bool> _match(_MatchRequest request) {
    final BlockRuleMatcher matcher = BlockRuleMatcher(request.rules);
    return [
      for (final List<String> post in request.posts)
        matcher.isBlocked(title: post[0], content: post[1]),
    ];
  }
}

class _MatchRequest {
  final List<BlockRuleLayer> rules;

  /// The title and the content of each post
  final List<List<String>> posts;

  const _MatchRequest(this.rules, this.posts);
}
