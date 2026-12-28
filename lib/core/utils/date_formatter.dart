import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// Format tanggal Indonesia dan ISO 8601 untuk database.
abstract final class DateFormatter {
  static const _locale = 'id_ID';

  /// Wajib dipanggil sekali sebelum memformat tanggal.
  static Future<void> init() => initializeDateFormatting(_locale);

  /// "8 Januari 2027"
  static String panjang(DateTime tanggal) =>
      DateFormat('d MMMM yyyy', _locale).format(tanggal);

  /// "8 Jan 2027"
  static String pendek(DateTime tanggal) =>
      DateFormat('d MMM yyyy', _locale).format(tanggal);

  /// "2027-01-08", bentuk yang disimpan di database.
  static String keDatabase(DateTime tanggal) =>
      DateFormat('yyyy-MM-dd').format(tanggal);

  static DateTime dariDatabase(String teks) => DateTime.parse(teks);
}
