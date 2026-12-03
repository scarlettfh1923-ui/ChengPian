import 'package:intl/intl.dart';

/// 用更口语的相对日期，避免「A · B · C」式的中点拼接。
String formatTimeLabel(DateTime time, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final local = time.toLocal();
  final today = DateTime(n.year, n.month, n.day);
  final day = DateTime(local.year, local.month, local.day);
  final diff = today.difference(day).inDays;
  final hm = DateFormat('HH:mm').format(local);
  if (diff == 0) return '今天 $hm';
  if (diff == 1) return '昨天 $hm';
  if (diff < 7) {
    const weeks = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return '${weeks[local.weekday - 1]} $hm';
  }
  if (local.year == n.year) {
    return DateFormat('M月d日').format(local);
  }
  return DateFormat('yyyy年M月d日').format(local);
}

String greetingFor(DateTime now) {
  final h = now.hour;
  if (h < 5) return '夜还早，有一句想留下的话，可以先说出来。';
  if (h < 11) return '早上好。有一句想留下的话，可以先说出来。';
  if (h < 14) return '有一句想留下的话，可以先说出来。';
  if (h < 18) return '下午好。有一句想留下的话，可以先说出来。';
  if (h < 22) return '晚上好。有一句想留下的话，可以先说出来。';
  return '夜深了。有一句想留下的话，可以先说出来。';
}


String formatCount(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer();
  if (n < 0) buf.write('-');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

String formatMonthDay(DateTime t) => '${t.month}月${t.day}日';

String formatMonthDayTime(DateTime t) {
  final hh = t.hour.toString().padLeft(2, '0');
  final mm = t.minute.toString().padLeft(2, '0');
  return '${t.month}月${t.day}日 $hh:$mm';
}
