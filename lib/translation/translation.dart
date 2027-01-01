import 'package:get/get.dart';

class AppTranslation extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'zh_CN': {
          'MeRead': 'MeRead',
          'confirm': '确定',
          'cancel': '取消',
          'open': '开启',
          'close': '关闭',

          // Route: /
          'markAllAsRead': '全标已读',
          'fullTextSearch': '全文搜索',
          'FeedIsEmpty': '订阅源为空，请添加订阅源后再尝试',
          'refreshFailed': '@count 个订阅源更新失败',
          'refreshSuccess': '更新成功',
          'allFeeds': '全部订阅',
          'openLinkFailed': '无法打开链接',

          // Route: /add_feed
          'addFeed': '添加订阅',
          'feedAddress': '订阅源地址',
          'pasteAddress': '粘贴地址',
          'resloveAddress': '解析地址',
          'feedAlreadyExists': '订阅源已存在',
          'feedResolveError': '解析订阅源失败',
          'feedCategory': '订阅源分类',
          'defaultCategory': '默认分类',
          'fullText': '获取全文',
          'fullTextInfo': '自动抓取文章全文内容',
          'openType': '打开方式',
          'openInApp': '内置阅读器',
          'openInAppTab': '内置标签页',
          'openInBrowser': '系统浏览器',
          'saveFeed': '保存',
          'deleteFeed': '删除',

          // Route: /edit_feed
          'editFeed': '编辑订阅源',
          'feedName': '订阅源名称',

          // Route: /setting
          'moreSetting': '更多设置',

          // Route: /setting/display
          'displaySetting': '显示设置',
          'displaySettingInfo': '主题，动效，缩放，语言',
          'darkMode': '深色模式',
          'followSystem': '跟随系统',
          'dynamicColor': '动态颜色',
          'dynamicColorInfo': '根据壁纸自动调整主题颜色',
          'globalFont': '全局字体',
          'defaultFont': '默认字体',
          'importFont': '导入',
          'animationEffect': '动画效果',
          'animationEffectInfo': '重启应用后生效',
          'smoothScrolling': '平滑滚动',
          'fadeInAndOut': '淡入淡出',
          'textScale': '字体缩放',
          'textScaleFactor': '字体缩放系数：',
          'language': '语言',
          'systemLanguage': '系统语言',
          'zh_CN': '简体中文',
          'en_US': 'English',

          // Route: /setting/read
          'readSetting': '阅读设置',
          'readSettingInfo': '字体，行高，边距，对齐',
          'fontSize': '字体大小',
          'lineHeight': '行高',
          'pagePadding': '页面边距',
          'textAlign': '文本对齐',
          'leftAlign': '左对齐',
          'rightAlign': '右对齐',
          'justifyAlign': '两端对齐',
          'centerAlign': '居中对齐',

          // Route: /setting/resolve
          'resolveSetting': '解析设置',
          'resolveSettingInfo': '启动时刷新，屏蔽规则，订阅管理，使用代理',
          'refreshOnStartup': '启动时刷新',
          'refreshOnStartupInfo': '启动应用时自动拉取订阅源更新',
          'blockRule': '屏蔽规则',
          'blockRuleInfo': '三层白名单和黑名单关键词筛选',
          'add': '添加',
          'useProxy': '使用代理',
          'useProxyInfo': '网络请求时使用代理服务器',
          'useProxyFailedInfo': '代理地址和端口不能为空',
          'proxyAddress': '代理地址',
          'proxyPort': '代理端口',
          'notSet': '未设置',

          // Route: /setting/resolve/block_rule
          'blockRuleDescription': '文章从第一层开始逐层判断标题和内容：\n'
              '• 命中白名单：直接通过，不再判断后面的层\n'
              '• 命中黑名单：进入下一层，第三层则过滤掉\n'
              '• 都没命中：直接通过\n'
              '同一层同时命中时白名单优先。修改后对新获取的文章生效。\n'
              '关键词不分大小写和全角半角，英文单词和数字按整词匹配。',
          'blockRuleIncomplete': '有的层黑名单还是空的，目前不会过滤任何文章。三层黑名单都要填写。',
          'keywordHelper': '多个关键词用逗号隔开',
          'blockRuleLayer1': '第一层',
          'blockRuleLayer2': '第二层',
          'blockRuleLayer3': '第三层',
          'whitelist': '白名单',
          'blacklist': '黑名单',
          'whitelistInfo': '命中则直接通过',
          'blacklistNextInfo': '命中则进入下一层',
          'blacklistBlockInfo': '命中则过滤掉',
          'addWhitelistWord': '添加白名单关键词',
          'addBlacklistWord': '添加黑名单关键词',
          'noKeyword': '暂无关键词',

          // Route: /setting/resolve/feed_manage
          'feedManage': '订阅管理',
          'feedManageInfo': '添加或删除订阅地址',
          'noFeed': '暂无订阅，点击右下角添加',
          'feedAdded': '订阅已添加',
          'deleteFeedConfirm': '删除「@title」？该订阅的所有文章也会一起删除。',

          // Route: /setting/data_manage
          'dataManage': '数据管理',
          'dataManageInfo': '导入，导出，清除数据',
          'importOpml': '导入 OPML',
          'importOpmlInfo': '从 OPML 文件导入订阅源',
          'exportOpml': '导出 OPML',
          'exportOpmlInfo': '导出所有订阅源到 OPML 文件',

          // Route: /setting/about
          'aboutApp': '关于应用',
          'aboutAppInfo': '版本，开源地址，联系作者',
          'appInfo': 'Material You 风格的 RSS 阅读器',
          'openSource': '开源地址',
          'contactAuthor': '联系作者',
        },
        'en_US': {}
      };
}
