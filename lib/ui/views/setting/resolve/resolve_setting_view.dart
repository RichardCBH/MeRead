import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meread/ui/viewmodels/settings/resolve/resolve_setting_controller.dart';

class ResolveSettingView extends StatelessWidget {
  const ResolveSettingView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(ResolveSettingController());
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar.large(
            title: Text('resolveSetting'.tr),
          ),
          SliverList.list(
            children: [
              Obx(() => SwitchListTile(
                    value: c.refreshOnStartup.value,
                    onChanged: c.changeRefreshOnStartup,
                    title: Text('refreshOnStartup'.tr),
                    subtitle: Text(
                      'refreshOnStartupInfo'.tr,
                      style: TextStyle(color: Get.theme.colorScheme.outline),
                    ),
                    secondary: const Icon(Icons.refresh_rounded),
                  )),
              ListTile(
                leading: const Icon(Icons.block_rounded),
                title: Text('blockRule'.tr),
                subtitle: Text(
                  'blockRuleInfo'.tr,
                  style: TextStyle(color: Get.theme.colorScheme.outline),
                ),
                onTap: () => Get.toNamed('/setting/resolve/block_rule'),
              ),
              ListTile(
                leading: const Icon(Icons.rss_feed_rounded),
                title: Text('feedManage'.tr),
                subtitle: Text(
                  'feedManageInfo'.tr,
                  style: TextStyle(color: Get.theme.colorScheme.outline),
                ),
                onTap: () => Get.toNamed('/setting/resolve/feed_manage'),
              ),
              Obx(
                () => SwitchListTile(
                  value: c.useProxy.value,
                  onChanged: c.changeUseProxy,
                  title: Text('useProxy'.tr),
                  subtitle: Text(
                    'useProxyInfo'.tr,
                    style: TextStyle(color: Get.theme.colorScheme.outline),
                  ),
                  secondary: const Icon(Icons.public_rounded),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.link_rounded),
                title: Text('proxyAddress'.tr),
                subtitle: Obx(() => Text(
                      c.proxyAddress.value.isEmpty
                          ? 'notSet'.tr
                          : c.proxyAddress.value,
                      style: TextStyle(color: Get.theme.colorScheme.outline),
                    )),
                onTap: () {
                  final controller =
                      TextEditingController(text: c.proxyAddress.value);
                  Get.dialog(
                    AlertDialog(
                      icon: const Icon(Icons.link_rounded),
                      title: Text('proxyAddress'.tr),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: InputDecoration(
                          border: const UnderlineInputBorder(),
                          hintText: 'proxyAddress'.tr,
                        ),
                      ),
                      actions: [
                        TextButton(
                          child: Text('cancel'.tr),
                          onPressed: () {
                            Get.back();
                          },
                        ),
                        TextButton(
                          child: Text('confirm'.tr),
                          onPressed: () {
                            c.changeProxyAddress(controller.text);
                            Get.back();
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.tag_rounded),
                title: Text('proxyPort'.tr),
                subtitle: Obx(() => Text(
                      c.proxyPort.value.toString().isEmpty
                          ? 'notSet'.tr
                          : c.proxyPort.value.toString(),
                      style: TextStyle(color: Get.theme.colorScheme.outline),
                    )),
                onTap: () {
                  final controller =
                      TextEditingController(text: c.proxyPort.value.toString());
                  Get.dialog(
                    AlertDialog(
                      icon: const Icon(Icons.tag_rounded),
                      title: Text('proxyPort'.tr),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: InputDecoration(
                          border: const UnderlineInputBorder(),
                          hintText: 'proxyPort'.tr,
                        ),
                      ),
                      actions: [
                        TextButton(
                          child: Text('cancel'.tr),
                          onPressed: () {
                            Get.back();
                          },
                        ),
                        TextButton(
                          child: Text('confirm'.tr),
                          onPressed: () {
                            c.changeProxyPort(controller.text);
                            Get.back();
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
