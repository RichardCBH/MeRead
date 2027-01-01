import 'package:meread/models/post.dart';

class DateHelper {
  static final RegExp _rfc822 = RegExp(
    r'^(?:[a-z]+, ?)?(\d{1,2}) ([a-z]{3})[a-z]* (\d{4}) '
    r'(\d{1,2}):(\d{2})(?::(\d{2}))? ?([a-z]+|[+-]\d{2}:?\d{2})?$',
    caseSensitive: false,
  );

  static const List<String> _months = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];

  /// Hours from UTC of the zone names in RFC 822
  static const Map<String, int> _zones = {
    'z': 0, 'ut': 0, 'utc': 0, 'gmt': 0, //
    'est': -5, 'edt': -4, 'cst': -6, 'cdt': -5,
    'mst': -7, 'mdt': -6, 'pst': -8, 'pdt': -7,
  };

  /// Parse the date of a feed item, in ISO 8601 (Atom) or RFC 822 (RSS).
  ///
  /// A date without a known zone is taken as local time.
  static DateTime? parse(String? value) {
    if (value == null) return null;
    final String text = _normalize(value);
    final DateTime? iso = DateTime.tryParse(text);
    if (iso != null) return iso.toLocal();
    final DateTime? wallTime = _parseWallTime(text);
    final Duration? offset = _parseOffset(text);
    if (wallTime == null || offset == null) return wallTime;
    return DateTime.utc(
      wallTime.year,
      wallTime.month,
      wallTime.day,
      wallTime.hour,
      wallTime.minute,
      wallTime.second,
    ).subtract(offset).toLocal();
  }

  /// Correct the posts of one feed that were saved before 0.7.3, when the zone
  /// of RFC 822 dates was ignored. Returns the posts that changed.
  ///
  /// [dates] holds the raw date of every item in the feed by its link. A post
  /// is only recognized as wrong when it has exactly the time the old version
  /// would have saved, so running this again changes nothing. Posts that are no
  /// longer in the feed are shifted by the same amount as the others.
  static List<Post> correctSavedPosts(
    List<Post> posts,
    Map<String, String?> dates,
  ) {
    Duration? shift;
    for (final Post post in posts) {
      final String? value = dates[post.link];
      if (value == null) continue;
      final DateTime? wrong = _parseWallTime(_normalize(value));
      final DateTime? right = parse(value);
      if (wrong == null || right == null) continue;
      if (post.pubDate.isAtSameMomentAs(wrong) &&
          !right.isAtSameMomentAs(wrong)) {
        shift = right.difference(wrong);
        break;
      }
    }
    if (shift == null) return [];
    for (final Post post in posts) {
      post.pubDate = post.pubDate.add(shift);
    }
    return posts;
  }

  static String _normalize(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Read an RFC 822 date as local time, ignoring its zone.
  static DateTime? _parseWallTime(String text) {
    final RegExpMatch? match = _rfc822.firstMatch(text);
    if (match == null) return null;
    final int month = _months.indexOf(match[2]!.toLowerCase()) + 1;
    if (month == 0) return null;
    return DateTime(
      int.parse(match[3]!),
      month,
      int.parse(match[1]!),
      int.parse(match[4]!),
      int.parse(match[5]!),
      int.parse(match[6] ?? '0'),
    );
  }

  static Duration? _parseOffset(String text) {
    final String? zone = _rfc822.firstMatch(text)?[7]?.toLowerCase();
    if (zone == null) return null;
    if (!zone.startsWith(RegExp('[+-]'))) {
      final int? hours = _zones[zone];
      return hours == null ? null : Duration(hours: hours);
    }
    final String digits = zone.substring(1).replaceAll(':', '');
    final Duration offset = Duration(
      hours: int.parse(digits.substring(0, 2)),
      minutes: int.parse(digits.substring(2)),
    );
    return zone.startsWith('-') ? -offset : offset;
  }
}
