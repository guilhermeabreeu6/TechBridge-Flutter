import 'package:intl/intl.dart';

import 'labels.dart';

abstract final class Fmt {
  static final _num = NumberFormat.decimalPattern('pt_BR');
  static final _money = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  static final _date = DateFormat('dd/MM/yyyy', 'pt_BR');

  static String number(double v) => _num.format(v == v.roundToDouble() ? v.round() : v);
  static String quantity(double v, String unit) => '${number(v)} ${Labels.unit(unit)}';
  static String money(double v) => _money.format(v);
  static String date(DateTime d) => _date.format(d.toLocal());
  static String kg(double v) => '${number(double.parse(v.toStringAsFixed(1)))} kg';
}
