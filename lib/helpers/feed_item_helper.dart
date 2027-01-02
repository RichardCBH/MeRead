import 'package:dart_rss/dart_rss.dart';
import 'package:meread/helpers/date_helper.dart';
import 'package:meread/helpers/post_age_helper.dart';
import 'package:meread/models/post.dart';

/// An item of an RSS or Atom feed.
class FeedItem {
  final String title;
  final String link;
  final String content;
  final String? date;

  FeedItem({String? title, String? link, String? content, this.date})
      : title = title?.trim() ?? '',
        link = link?.trim() ?? '',
        content = content ?? '';
}

class FeedItemHelper {
  /// Read the items of a feed. An item without a title or a link is left out,
  /// as it can neither be shown nor opened.
  static List<FeedItem> parse(String xml) =>
      _parse(xml).where((i) => i.title != '' && i.link != '').toList();

  static Iterable<FeedItem> _parse(String xml) {
    final RssFeed rssFeed;
    try {
      rssFeed = RssFeed.parse(xml);
    } catch (e) {
      return AtomFeed.parse(xml).items.map((item) => FeedItem(
            title: item.title,
            link: item.links.isEmpty ? null : item.links.first.href,
            content: item.content ?? item.summary,
            date: item.updated,
          ));
    }
    return rssFeed.items.map((item) => FeedItem(
          title: item.title,
          link: item.link,
          content: item.description,
          date: item.pubDate,
        ));
  }

  /// Compare the items of a feed with its saved posts and return the posts to
  /// save: the new ones that are not too old and not blocked, and the saved
  /// ones whose title or date changed in the feed.
  ///
  /// Every item is checked by its link. The dates cannot tell which items are
  /// new, because many feeds are not sorted, pin old items to the top or add
  /// items later than they are dated.
  static List<Post> merge(
    List<FeedItem> items,
    List<Post> savedPosts, {
    required bool Function(String title) isBlocked,
    bool fullText = false,
  }) {
    final Map<String, Set<String>> titles = {};
    for (final FeedItem item in items) {
      titles.putIfAbsent(item.link, () => {}).add(item.title);
    }
    // Some feeds use one link for several items.
    String keyOf(String link, String title) =>
        (titles[link]?.length ?? 0) > 1 ? '$link\n$title' : link;

    final Map<String, Post> saved = {
      for (final Post post in savedPosts)
        keyOf(post.link.trim(), post.title): post,
    };
    final Set<String> seen = {};
    final List<Post> result = [];
    for (final FeedItem item in items) {
      final String key = keyOf(item.link, item.title);
      if (!seen.add(key)) continue;
      final DateTime? date = DateHelper.parse(item.date);
      final Post? post = saved[key];
      if (post != null) {
        if (_update(post, item, date)) result.add(post);
        continue;
      }
      if (date != null && PostAgeHelper.isExpired(date)) continue;
      if (isBlocked(item.title)) continue;
      result.add(Post(
        title: item.title,
        link: item.link,
        content: item.content,
        pubDate: date ?? DateTime.now(),
        read: false,
        favorite: false,
        fullText: fullText,
      ));
    }
    return result;
  }

  static bool _update(Post post, FeedItem item, DateTime? date) {
    final DateTime pubDate = date ?? post.pubDate;
    if (post.title == item.title && post.pubDate.isAtSameMomentAs(pubDate)) {
      return false;
    }
    post.title = item.title;
    post.pubDate = pubDate;
    if (!post.fullText) post.content = item.content;
    return true;
  }
}
