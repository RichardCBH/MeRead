import 'package:dart_rss/dart_rss.dart';
import 'package:get/get.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/helpers/date_helper.dart';
import 'package:meread/helpers/dio_helper.dart';
import 'package:meread/helpers/feed_item_helper.dart';
import 'package:meread/helpers/isar_helper.dart';
import 'package:meread/helpers/log_helper.dart';
import 'package:meread/helpers/prefs_helper.dart';
import 'package:meread/models/category.dart';
import 'package:meread/models/feed.dart';
import 'package:meread/models/post.dart';

class ResolveHelper {
  /// Parse a Feed with a url.
  static Future<Feed?> parseFeed(
    String url, [
    Category? category,
    String? feedTitle,
  ]) async {
    category ??= Category(
      name: 'defaultCategory'.tr,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    try {
      final response = await DioHelper.get(url);
      final postXmlString = response.data;
      try {
        /* Parse on RSS */
        final RssFeed rssFeed = RssFeed.parse(postXmlString);
        feedTitle = rssFeed.title;
        final Feed feed = Feed(
          title: feedTitle ?? '',
          url: url,
          description: rssFeed.description ?? '',
          fullText: false,
          openType: Feed.openInBrowser,
        );
        feed.category.value = category;
        return feed;
      } catch (e) {
        /* Parse on Atom */
        final AtomFeed atomFeed = AtomFeed.parse(postXmlString);
        final Feed feed = Feed(
          title: atomFeed.title ?? '',
          url: url,
          description: atomFeed.subtitle ?? '',
          fullText: false,
          openType: Feed.openInBrowser,
        );
        feed.category.value = category;
        return feed;
      }
    } catch (e) {
      LogHelper.e('[feed] Parse Feed Error: $e');
      return null;
    }
  }

  /// Parse List<Feed>
  static Future<List<int>> reslovePosts(List<Feed> feeds) async {
    int errorCount = 0;
    for (final Feed feed in feeds) {
      bool res = await _reslovePost(feed);
      if (!res) {
        errorCount++;
      }
    }
    return [feeds.length, errorCount];
  }

  /// Parse a Feed to get update
  static Future<bool> _reslovePost(Feed feed) async {
    try {
      final response = await DioHelper.get(feed.url);
      final List<FeedItem> items = FeedItemHelper.parse(response.data);
      final List<Post> savedPosts = await IsarHelper.getPostsByFeeds([feed]);
      // Posts saved by versions that ignored the time zone
      final List<Post> corrected = DateHelper.correctSavedPosts(savedPosts, {
        for (final FeedItem item in items) item.link: item.date,
      });
      final BlockRuleMatcher matcher = BlockRuleMatcher(PrefsHelper.blockRules);
      final List<Post> merged = FeedItemHelper.merge(
        items,
        savedPosts,
        isBlocked: matcher.isBlocked,
        fullText: feed.fullText,
      );
      for (final Post post in merged) {
        post.feed.value = feed;
      }
      IsarHelper.savePosts({...corrected, ...merged}.toList());
      return true;
    } catch (e) {
      LogHelper.e('[feed] Refresh Feed Error: ${feed.url}: $e');
      return false;
    }
  }
}
