import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meread/models/feed.dart';
import 'package:meread/ui/viewmodels/settings/resolve/feed_manage_controller.dart';

class FeedManageView extends StatelessWidget {
  const FeedManageView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(FeedManageController());
    final Color outline = Theme.of(context).colorScheme.outline;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(c),
        icon: const Icon(Icons.add_rounded),
        label: Text('addFeed'.tr),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar.large(
            title: Text('feedManage'.tr),
          ),
          Obx(() {
            if (c.feeds.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text('noFeed'.tr, style: TextStyle(color: outline)),
                ),
              );
            }
            return SliverList.list(
              children: [
                for (final Feed feed in c.feeds)
                  ListTile(
                    leading: const Icon(Icons.rss_feed_rounded),
                    title: Text(feed.title),
                    subtitle: Text(feed.url, style: TextStyle(color: outline)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      tooltip: 'deleteFeed'.tr,
                      onPressed: () => _showDeleteDialog(c, feed),
                    ),
                    onTap: () => Get.toNamed('/editFeed', arguments: feed)
                        ?.then((_) => c.loadFeeds()),
                  ),
              ],
            );
          }),
          // Keeps the last feed clear of the add button.
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }

  void _showAddDialog(FeedManageController c) {
    final controller = TextEditingController();
    Future<void> submit() async {
      if (await c.addFeed(controller.text) && (Get.isDialogOpen ?? false)) {
        Get.back();
      }
    }

    Get.dialog(
      AlertDialog(
        icon: const Icon(Icons.add_rounded),
        title: Text('addFeed'.tr),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            border: const UnderlineInputBorder(),
            hintText: 'feedAddress'.tr,
          ),
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr),
          ),
          Obx(
            () => TextButton(
              onPressed: c.isAdding.value ? null : submit,
              child: c.isAdding.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('confirm'.tr),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(FeedManageController c, Feed feed) {
    Get.dialog(
      AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: Text('deleteFeed'.tr),
        content: Text('deleteFeedConfirm'.trParams({'title': feed.title})),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr),
          ),
          TextButton(
            onPressed: () {
              c.deleteFeed(feed);
              Get.back();
            },
            child: Text('confirm'.tr),
          ),
        ],
      ),
    );
  }
}
