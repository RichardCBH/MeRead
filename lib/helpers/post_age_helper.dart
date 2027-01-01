import 'package:meread/models/post.dart';

class PostAgeHelper {
  /// Posts published longer ago than this are deleted, except for favorites.
  static const Duration maxAge = Duration(hours: 72);

  static DateTime get oldestKept => DateTime.now().subtract(maxAge);

  static bool isExpired(DateTime pubDate) => pubDate.isBefore(oldestKept);

  /// Sort by the time of publication. Posts of the same time keep the order in
  /// which they were saved, which is their order in the feed.
  static void sortNewestFirst(List<Post> posts) {
    posts.sort((a, b) {
      final int byDate = b.pubDate.compareTo(a.pubDate);
      return byDate != 0 ? byDate : (a.id ?? 0).compareTo(b.id ?? 0);
    });
  }
}
