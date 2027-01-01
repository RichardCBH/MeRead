import 'package:html/parser.dart';

/// Finds keywords in the title and the HTML content of a post.
class KeywordHelper {
  /// Stands for the border of a block, which no keyword can cross.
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

  static const Set<String> _inlineTags = {
    'a', 'abbr', 'b', 'bdi', 'bdo', 'cite', 'code', 'del', 'dfn', 'em', //
    'font', 'i', 'ins', 'kbd', 'mark', 'q', 's', 'samp', 'small', 'span',
    'strike', 'strong', 'sub', 'sup', 'time', 'u', 'var', 'wbr',
  };

  /// Comments, elements whose content is not shown, and tags. Building the DOM
  /// of every saved post instead takes seconds.
  static final RegExp _markup = RegExp(
    r'<!--[\s\S]*?(?:-->|$)'
    r'|<(script|style|template)\b[\s\S]*?(?:</\1\s*>|$)'
    r'|</?([a-z][^\s/>]*)'
    r"""(?:"[^"]*"|'[^']*'|[^"'<>])*>"""
    r'|<[!?][^>]*>',
    caseSensitive: false,
  );
  static final RegExp _entity = RegExp(r'&#?\w+;');
  static final Map<String, String> _entities = {};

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

  /// The normalized text of a post that [contains] searches.
  static String searchText({required String title, required String content}) {
    // The title is usually plain text, but some feeds put HTML into it.
    return [title, _plainText(title), _plainText(content)]
        .map(normalize)
        .join(_border);
  }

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

  static String _plainText(String html) => html.replaceAllMapped(_markup, (m) {
        final String? tag = m[2]?.toLowerCase();
        final bool isInline = tag == null || _inlineTags.contains(tag);
        return isInline ? '' : _border;
      }).replaceAllMapped(
        _entity,
        (m) => _entities[m[0]!] ??= parseFragment(m[0]!).text ?? '',
      );
}
