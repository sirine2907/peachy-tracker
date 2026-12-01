const kUserName = 'Sirine';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int v) => v.toString().padLeft(2, '0');

/// 'yyyy-MM-dd' - used as a storage key for anything per day.
String dayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

DateTime dayFromKey(String key) => DateTime.parse(key);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String hhmm(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String prettyDay(DateTime d) => '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

String shortDay(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String greeting(DateTime d) {
  if (d.hour < 12) return 'Good morning';
  if (d.hour < 18) return 'Good afternoon';
  return 'Good evening';
}

/// Rounded number with thousands separator: 2200 -> "2,200".
String n0(num v) {
  final r = v.round();
  final s = r.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return r < 0 ? '-$b' : b.toString();
}

String n1(num v) => v.toStringAsFixed(1);

String newId() => DateTime.now().microsecondsSinceEpoch.toString();
