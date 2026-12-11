import 'package:intl/intl.dart';

final NumberFormat _money = NumberFormat.currency(symbol: '\$');

String formatMoney(double value) => _money.format(value);

String formatDate(DateTime date) => DateFormat('d MMM').format(date);

String formatDateLong(DateTime date) => DateFormat('d MMMM yyyy').format(date);
