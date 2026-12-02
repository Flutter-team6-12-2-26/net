import 'dart:io';

class DateFormatter {
  DateFormatter._();

  static const List<String> _khmerMonths = [
    'មករា',
    'កុម្ភៈ',
    'មីនា',
    'មេសា',
    'ឧសភា',
    'មិថុនា',
    'កក្កដា',
    'សីហា',
    'កញ្ញា',
    'តុលា',
    'វិច្ឆិកា',
    'ធ្នូ',
  ];

  /// Parses common RSS (RFC 822) and Atom (ISO 8601) date strings.
  static DateTime parseRssDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return DateTime.now();
    final trimmed = raw.trim();

    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso.toLocal();

    try {
      return HttpDate.parse(trimmed).toLocal();
    } catch (_) {
      return DateTime.now();
    }
  }

  /// Formats a DateTime into a concise Khmer relative or calendar string.
  static String formatRelative(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'អម្បាញ់មិញ';
    if (diff.inMinutes < 60) return '${diff.inMinutes} នាទីមុន';
    if (diff.inHours < 24) return '${diff.inHours} ម៉ោងមុន';
    if (diff.inDays < 7) return '${diff.inDays} ថ្ងៃមុន';
    return '${date.day} ${_khmerMonths[date.month - 1]} ${date.year}';
  }

  static String formatFull(DateTime date) {
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${_khmerMonths[date.month - 1]} ${date.year} • $hh:$mm';
  }
}
