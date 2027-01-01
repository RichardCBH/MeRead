import 'package:html/parser.dart';

/// Finds keywords in the title of a post.
class KeywordHelper {
  /// Separates two texts, so that no keyword matches across them.
  static const String _border = '\u0001';

  static final RegExp _separators = RegExp(r'[,，、;；\n]');
  static final RegExp _invisible = RegExp('[\u00AD\u200B-\u200F\u2060\uFEFF]');
  static final RegExp _fullWidth = RegExp('[\uFF01-\uFF5E]');
  static final RegExp _whitespace = RegExp(r'\s+');
  static const String _cjk =
      r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]';
  static final RegExp _cjkWhitespace = RegExp(
    '(?<=$_cjk) | (?=$_cjk)',
    unicode: true,
  );

  static final RegExp _html = RegExp('[<&]');

  /// Split an input such as "广告，促销" into its keywords.
  static List<String> split(String input) => input
      .split(_separators)
      .map((word) => word.trim())
      .where((word) => normalize(word).isNotEmpty)
      .toList();

  /// Bring different spellings of the same text to one form: lower case, half
  /// width, and no spaces next to Chinese or Japanese characters, as many
  /// sites write "AI 手机" for "AI手机".
  static String normalize(String text) => text
      .replaceAll(_invisible, '')
      .replaceAllMapped(
        _fullWidth,
        (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0xFEE0),
      )
      .replaceAll(_whitespace, ' ')
      .replaceAll(_cjkWhitespace, '')
      .trim()
      .toLowerCase();

  /// The normalized text of a title that [pattern] searches.
  static String searchText(String title) => [
        title,
        // Titles are usually plain text, but some feeds put HTML into them.
        if (title.contains(_html)) parseFragment(title).text ?? '',
      ].map(normalize).join(_border);

  /// The pattern that finds the keyword in a text made by [searchText], or null
  /// if the keyword has no visible character.
  ///
  /// Words and numbers only match as a whole, so "AI" is not found in "said"
  /// and "1月" is not found in "11月".
  static RegExp? pattern(String keyword) {
    final String word = normalize(keyword);
    if (word.isEmpty) return null;
    String start = '';
    String end = '';
    for (final String kind in [r'\p{Script=Latin}', r'\d']) {
      if (RegExp('^$kind', unicode: true).hasMatch(word)) start = '(?<!$kind)';
      if (RegExp('$kind\$', unicode: true).hasMatch(word)) end = '(?!$kind)';
    }
    return RegExp('$start${RegExp.escape(word)}$end', unicode: true);
  }
}
