import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/helpers/isar_helper.dart';
import 'package:meread/helpers/log_helper.dart';
import 'package:meread/helpers/prefs_helper.dart';
import 'package:meread/helpers/resolve_helper.dart';
import 'package:meread/models/category.dart';
import 'package:meread/models/feed.dart';
import 'package:meread/models/post.dart';
import 'package:url_launcher/url_launcher_string.dart';

class HomeController extends GetxController {
  RxList<Category> categorys = <Category>[].obs;
  RxMap<Feed, int> unreadCount = <Feed, int>{}.obs;
  RxList<Feed> feeds = <Feed>[].obs;
  RxList<Post> postList = <Post>[].obs;
  RxBool onlyUnread = false.obs;
  RxBool onlyFavorite = false.obs;
  RxString appBarTitle = 'MeRead'.tr.obs;

  final searchController = SearchController();
  int _lastLoad = 0;

  @override
  void onInit() {
    super.onInit();
    getFeeds().then((_) => getPosts());
    getUnreadCount();
  }

  Future<void> getFeeds() async {
    feeds.value = await IsarHelper.getFeeds();
    categorys.value = await IsarHelper.getCategorys();
    appBarTitle.value = 'MeRead'.tr;
  }

  Future<void> getUnreadCount() async {
    final List<Post> posts = await IsarHelper.getPosts();
    final Map<Feed, int> result = {};
    for (final Feed feed in feeds) {
      final int count =
          posts.where((p) => p.feed.value?.id == feed.id && !p.read).length;
      result[feed] = count;
    }
    unreadCount.value = result;
  }

  Future<void> getPosts() => _loadPosts();

  /// Show the posts of the current feeds that pass the block rules and [test].
  Future<void> _loadPosts({
    bool Function(Post post)? test,
    bool hideBlocked = true,
  }) async {
    final int load = ++_lastLoad;
    List<Post> posts = await IsarHelper.getPostsByFeeds(feeds);
    if (test != null) posts = posts.where(test).toList();
    if (hideBlocked) {
      final matcher = BlockRuleMatcher(PrefsHelper.blockRules);
      posts = posts.where((p) => !matcher.isBlocked(p.title)).toList();
    }
    // A later call may have finished first.
    if (load == _lastLoad) postList.value = posts;
  }

  Future<void> refreshPosts() async {
    if (feeds.isEmpty) {
      Fluttertoast.showToast(msg: 'FeedIsEmpty'.tr);
      return;
    }
    List<int> result = await ResolveHelper.reslovePosts(feeds);
    getPosts();
    if (result[1] > 0) {
      Fluttertoast.showToast(
        msg: 'refreshFailed'.trParams({'count': result[1].toString()}),
      );
    } else {
      Fluttertoast.showToast(msg: 'refreshSuccess'.tr);
    }
  }

  Future<void> focusAllFeeds() async {
    feeds.value = await IsarHelper.getFeeds();
    await getPosts();
    onlyUnread.value = false;
    onlyFavorite.value = false;
    appBarTitle.value = 'MeRead'.tr;
    Get.back();
  }

  // Focus on a category
  Future<void> focusCategory(Category category) async {
    feeds.value = category.feeds.toList();
    await getPosts();
    onlyUnread.value = false;
    onlyFavorite.value = false;
    appBarTitle.value = category.name;
    Get.back();
  }

  // Focus on a feed
  Future<void> focusFeed(Feed feed) async {
    feeds.value = [feed];
    await getPosts();
    onlyUnread.value = false;
    onlyFavorite.value = false;
    appBarTitle.value = feed.title;
    Get.back();
  }

  // Filter unread
  Future<void> filterUnread() async {
    if (onlyUnread.value) {
      onlyUnread.value = false;
      getPosts();
    } else {
      onlyUnread.value = true;
      onlyFavorite.value = false;
      await _loadPosts(test: (p) => !p.read);
    }
  }

  // Filter favorite
  Future<void> filterFavorite() async {
    if (onlyFavorite.value) {
      onlyFavorite.value = false;
      getPosts();
    } else {
      onlyFavorite.value = true;
      onlyUnread.value = false;
      // The user picked these posts, so the block rules do not hide them.
      await _loadPosts(test: (p) => p.favorite, hideBlocked: false);
    }
  }

  // Open a post the way its feed is set to
  Future<void> openPost(Post post) async {
    final int openType = post.feed.value?.openType ?? Feed.openInBrowser;
    if (openType == Feed.openInApp) {
      await Get.toNamed('/post', arguments: post);
      getPosts();
      getUnreadCount();
      return;
    }
    bool opened = false;
    try {
      opened = await launchUrlString(
        post.link,
        mode: openType == Feed.openInAppTab
            ? LaunchMode.inAppBrowserView
            : LaunchMode.externalApplication,
      );
    } catch (e) {
      LogHelper.e('[post] Open link error: $e');
    }
    if (!opened) {
      Fluttertoast.showToast(msg: 'openLinkFailed'.tr);
      return;
    }
    post.read = true;
    IsarHelper.savePost(post);
    postList.refresh();
    getUnreadCount();
  }

  // Update a Post read status
  void updateReadStatus(Post post) {
    final int index = postList.indexOf(post);
    IsarHelper.updatePostRead(post);
    postList[index] = post;
  }

  // Mark all posts as read
  void markAllRead() {
    IsarHelper.markAllRead(postList);
    getPosts();
  }

  // Go to add feed view
  void toAddFeed() {
    Get.toNamed('/addFeed')?.then((_) => getFeeds().then((_) {
          getPosts();
          getUnreadCount();
        }));
  }

  // Go to setting view
  void toSetting() {
    Get.toNamed('/setting')?.then((_) => getFeeds().then((_) {
          getPosts();
          getUnreadCount();
        }));
  }

  // Go to edit feed view
  void toEditFeed(Feed value) {
    Get.toNamed('/editFeed', arguments: value)
        ?.then((_) => getFeeds().then((_) {
              getPosts();
              getUnreadCount();
            }));
  }
}
