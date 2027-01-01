import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meread/helpers/isar_helper.dart';
import 'package:meread/helpers/resolve_helper.dart';
import 'package:meread/models/feed.dart';

class FeedManageController extends GetxController {
  final RxList<Feed> feeds = <Feed>[].obs;
  final RxBool isAdding = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFeeds();
  }

  Future<void> loadFeeds() async {
    feeds.value = await IsarHelper.getFeeds();
  }

  /// Returns whether the feed was added.
  Future<bool> addFeed(String address) async {
    final String url = address.trim();
    if (url.isEmpty || isAdding.value) return false;
    isAdding.value = true;
    try {
      if (await IsarHelper.isExistsFeed(url) != null) {
        Fluttertoast.showToast(msg: 'feedAlreadyExists'.tr);
        return false;
      }
      final Feed? feed = await ResolveHelper.parseFeed(
        url,
        await IsarHelper.getCategoryByName('defaultCategory'.tr),
      );
      if (feed == null) {
        Fluttertoast.showToast(msg: 'feedResolveError'.tr);
        return false;
      }
      IsarHelper.saveFeed(feed);
      await loadFeeds();
      Fluttertoast.showToast(msg: 'feedAdded'.tr);
      return true;
    } finally {
      isAdding.value = false;
    }
  }

  Future<void> deleteFeed(Feed feed) async {
    await IsarHelper.deleteFeed(feed);
    await loadFeeds();
  }
}
