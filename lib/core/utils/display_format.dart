/// English relative time, dates and counts ("5 min ago", "26 Nov 2026").
abstract final class DisplayFormat {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String number(int n) => n.toString();

  /// "1 story" / "3 stories".
  static String plural(int n, String one, String many) =>
      '$n ${n == 1 ? one : many}';

  static String timeAgo(DateTime? utc, {DateTime? now}) {
    if (utc == null) return '';
    final diff = (now ?? DateTime.now()).toUtc().difference(utc);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) {
      return '${plural(diff.inHours, 'hour', 'hours')} ago';
    }
    if (diff.inDays < 7) return '${plural(diff.inDays, 'day', 'days')} ago';
    return fullDate(utc);
  }

  /// "26 Nov 2026" (or "26 Nov 2026, 12:02") in the device's local time.
  static String fullDate(DateTime utc, {bool withTime = false}) {
    final d = utc.toLocal();
    final date = '${d.day} ${_months[d.month - 1]} ${d.year}';
    if (!withTime) return date;
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '$date, $hh:$mm';
  }

  /// Rough reading time at ~220 words/min.
  static String readingTime(String text) {
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final mins = (words / 220).ceil().clamp(1, 60);
    return '$mins min read';
  }
}
