import 'package:meread/helpers/block_rule_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsHelper {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _migrateBlockList();
  }

  /// App Language
  static String get language => _prefs.getString('language') ?? 'system';
  static set language(String value) => _prefs.setString('language', value);

  // Theme mode
  static int get themeMode => _prefs.getInt('themeMode') ?? 0;
  static set themeMode(int value) => _prefs.setInt('themeMode', value);

  // Theme font
  static String get themeFont => _prefs.getString('themeFont') ?? 'system';
  static set themeFont(String value) => _prefs.setString('themeFont', value);

  // Use dynamic color
  static bool get useDynamicColor => _prefs.getBool('useDynamicColor') ?? true;
  static set useDynamicColor(bool value) =>
      _prefs.setBool('useDynamicColor', value);

  // Transition: {'cupertino': Transition.cupertino, 'fade': Transition.fade}
  static String get transition => _prefs.getString('transition') ?? 'cupertino';
  static set transition(String value) => _prefs.setString('transition', value);

  // Text scale factor
  static double get textScaleFactor =>
      _prefs.getDouble('textScaleFactor') ?? 1.0;
  static set textScaleFactor(double value) =>
      _prefs.setDouble('textScaleFactor', value);

  // Read view font size
  static int get readFontSize => _prefs.getInt('readFontSize') ?? 18;
  static set readFontSize(int value) => _prefs.setInt('readFontSize', value);

  // Read view line height
  static double get readLineHeight => _prefs.getDouble('readLineHeight') ?? 1.5;
  static set readLineHeight(double value) =>
      _prefs.setDouble('readLineHeight', value);

  // Read view page padding
  static int get readPagePadding => _prefs.getInt('readPagePadding') ?? 18;
  static set readPagePadding(int value) =>
      _prefs.setInt('readPagePadding', value);

  // Read view text align
  static String get readTextAlign =>
      _prefs.getString('readTextAlign') ?? 'justify';
  static set readTextAlign(String value) =>
      _prefs.setString('readTextAlign', value);

  /// Refresh feeds on startup
  static bool get refreshOnStartup =>
      _prefs.getBool('refreshOnStartup') ?? true;
  static set refreshOnStartup(bool value) =>
      _prefs.setBool('refreshOnStartup', value);

  /// Block rules when refresh feeds, from the first layer to the last
  static List<BlockRuleLayer> get blockRules => [
        for (int i = 0; i < BlockRuleHelper.layerCount; i++)
          BlockRuleLayer(
            whitelist: _prefs.getStringList(_whitelistKey(i)) ?? [],
            blacklist: _prefs.getStringList(_blacklistKey(i)) ?? [],
          ),
      ];
  static Future<void> setBlockWhitelist(int layer, List<String> value) =>
      _prefs.setStringList(_whitelistKey(layer), value);
  static Future<void> setBlockBlacklist(int layer, List<String> value) =>
      _prefs.setStringList(_blacklistKey(layer), value);

  static String _whitelistKey(int layer) => 'blockRuleWhitelist${layer + 1}';
  static String _blacklistKey(int layer) => 'blockRuleBlacklist${layer + 1}';

  /// Before 0.7.1 there was a single block list. A post is now blocked only
  /// when every layer's blacklist hits, so the old words go into all layers to
  /// keep blocking the same posts.
  static Future<void> _migrateBlockList() async {
    final List<String>? blockList = _prefs.getStringList('blockList');
    if (blockList == null) return;
    final List<String> words =
        blockList.where((w) => w.trim().isNotEmpty).toSet().toList();
    for (int i = 0; i < BlockRuleHelper.layerCount; i++) {
      await setBlockBlacklist(i, words);
    }
    await _prefs.remove('blockList');
  }

  /// Whether the feeds saved before 0.7.2 already open in the system browser
  static bool get openTypeMigrated =>
      _prefs.getBool('openTypeMigrated') ?? false;
  static set openTypeMigrated(bool value) =>
      _prefs.setBool('openTypeMigrated', value);

  /// Use proxy
  static bool get useProxy => _prefs.getBool('useProxy') ?? false;
  static set useProxy(bool value) => _prefs.setBool('useProxy', value);

  // Proxy address
  static String get proxyAddress => _prefs.getString('proxyAddress') ?? '';
  static set proxyAddress(String value) =>
      _prefs.setString('proxyAddress', value);

  // Proxy port
  static String get proxyPort => _prefs.getString('proxyPort') ?? '';
  static set proxyPort(String value) => _prefs.setString('proxyPort', value);
}
