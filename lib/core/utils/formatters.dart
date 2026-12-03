import 'package:intl/intl.dart';

/// "1 Oct – 15 Oct 2026" (tahun ikut di awal jika berbeda).
String formatDateRange(DateTime start, DateTime end) {
  final s = DateFormat(start.year == end.year ? 'd MMM' : 'd MMM yyyy').format(start);
  final e = DateFormat('d MMM yyyy').format(end);
  return '$s – $e';
}

/// "Rp1.250.000"
String formatRupiah(num value) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
).format(value);