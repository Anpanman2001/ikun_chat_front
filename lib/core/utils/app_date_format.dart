import 'package:intl/intl.dart';

/// 按当前 locale 输出简短日期，供元信息行共用。
String appShortDate(DateTime dateTime, String locale) {
  return DateFormat.yMd(locale).format(dateTime.toLocal());
}
