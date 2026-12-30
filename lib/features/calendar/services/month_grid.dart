/// Kotak kalender satu bulan, minggu mulai Senin. Null berarti kotak kosong.
List<DateTime?> monthGrid(DateTime month) {
  final first = DateTime(month.year, month.month);
  // Hari ke-0 bulan depan adalah hari terakhir bulan ini.
  final days = DateTime(month.year, month.month + 1, 0).day;
  final cells = <DateTime?>[
    ...List.filled(first.weekday - DateTime.monday, null),
    for (var day = 1; day <= days; day++)
      DateTime(month.year, month.month, day),
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return cells;
}
