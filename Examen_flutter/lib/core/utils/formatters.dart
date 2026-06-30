import 'package:intl/intl.dart';

class Formatters {
  static String amount(double value) {
    return '${NumberFormat('#,##0', 'fr_FR').format(value)} FCFA';
  }

  static String date(DateTime dt) {
    return DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(dt);
  }

  static String phone(String p) {
    if (p.length == 10) {
      return '${p.substring(0, 2)} ${p.substring(2, 4)} ${p.substring(4, 6)} '
          '${p.substring(6, 8)} ${p.substring(8, 10)}';
    }
    return p;
  }
}
