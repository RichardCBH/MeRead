import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meread/helpers/block_rule_helper.dart';
import 'package:meread/ui/viewmodels/settings/resolve/block_rule_controller.dart';

class BlockRuleView extends StatelessWidget {
  const BlockRuleView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(BlockRuleController());
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar.large(
            title: Text('blockRule'.tr),
          ),
          SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'blockRuleDescription'.tr,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.outline,
                    height: 1.5,
                  ),
                ),
              ),
              Obx(() => c.isIncomplete
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Text(
                        'blockRuleIncomplete'.tr,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          height: 1.5,
                        ),
                      ),
                    )
                  : const SizedBox.shrink()),
              for (int i = 0; i < BlockRuleHelper.layerCount; i++)
                _buildLayer(context, c, i),
              SizedBox(height: 16 + MediaQuery.of(context).padding.bottom),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLayer(BuildContext context, BlockRuleController c, int layer) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'blockRuleLayer${layer + 1}'.tr,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            _buildWords(context, c, layer, isWhitelist: true),
            _buildWords(context, c, layer, isWhitelist: false),
          ],
        ),
      ),
    );
  }

  Widget _buildWords(
    BuildContext context,
    BlockRuleController c,
    int layer, {
    required bool isWhitelist,
  }) {
    final bool isLastLayer = layer == BlockRuleHelper.layerCount - 1;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String info = isWhitelist
        ? 'whitelistInfo'
        : (isLastLayer ? 'blacklistBlockInfo' : 'blacklistNextInfo');
    final String addTitle =
        isWhitelist ? 'addWhitelistWord' : 'addBlacklistWord';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: Icon(
            isWhitelist ? Icons.check_circle_rounded : Icons.block_rounded,
            color: isWhitelist ? colors.primary : colors.error,
          ),
          title: Text((isWhitelist ? 'whitelist' : 'blacklist').tr),
          subtitle: Text(info.tr, style: TextStyle(color: colors.outline)),
          trailing: IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: addTitle.tr,
            onPressed: () => _showAddDialog(
              addTitle.tr,
              (word) => c.addWord(layer, word, isWhitelist: isWhitelist),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Obx(() {
            final List<String> words = isWhitelist
                ? c.layers[layer].whitelist
                : c.layers[layer].blacklist;
            if (words.isEmpty) {
              return Text(
                'noKeyword'.tr,
                style: TextStyle(color: colors.outline),
              );
            }
            return Wrap(
              spacing: 8,
              children: [
                for (final String word in words)
                  InputChip(
                    label: Text(word),
                    onDeleted: () =>
                        c.removeWord(layer, word, isWhitelist: isWhitelist),
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }

  void _showAddDialog(String title, ValueChanged<String> onAdd) {
    final controller = TextEditingController();
    void submit() {
      onAdd(controller.text);
      Get.back();
    }

    Get.dialog(
      AlertDialog(
        icon: const Icon(Icons.add_rounded),
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            border: const UnderlineInputBorder(),
            hintText: title,
            helperText: 'keywordHelper'.tr,
          ),
          onSubmitted: (_) => submit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr),
          ),
          TextButton(
            onPressed: submit,
            child: Text('confirm'.tr),
          ),
        ],
      ),
    );
  }
}
