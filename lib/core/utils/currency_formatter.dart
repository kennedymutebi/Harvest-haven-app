import 'package:intl/intl.dart';

class Money {
  Money._();

  static final _fmt = NumberFormat.decimalPattern('en_US');

  /// 484010 -> "484,010"
  static String number(num amount) => _fmt.format(amount);

  /// 484010 -> "UGX 484,010"
  static String ugx(num amount) => 'UGX ${number(amount)}';
}