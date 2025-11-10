String formatYMD(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? parseDateYMD(String? ymd) {
  if (ymd == null) return null;
  try {
    final p = ymd.split('-');
    if (p.length != 3) return null;
    return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  } catch (_) {
    return null;
  }
}

String humanDateRange(List<DateTime> ds) {
  if (ds.isEmpty) return '';
  final first = ds.first, last = ds.last;
  if (formatYMD(first) == formatYMD(last)) {
    return '${_month(first.month)} ${first.day}, ${first.year}';
  }
  return '${_month(first.month)} ${first.day}–${_month(last.month)} ${last.day}, ${last.year}';
}

String _month(int m) {
  const names = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  final idx = (m - 1).clamp(0, 11);
  return names[idx];
}
