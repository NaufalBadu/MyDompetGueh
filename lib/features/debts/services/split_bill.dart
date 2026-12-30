/// Bagian tiap teman saat total dibagi rata bersama saya. Dibulatkan ke
/// bawah; sisa pembagian menjadi tanggungan saya.
int friendShare({required int total, required int friends}) =>
    total ~/ (friends + 1);

/// "Ani, Budi" menjadi ['Ani', 'Budi']. Nama kosong dan kembar dibuang.
List<String> parseNames(String text) {
  final seen = <String>{};
  return [
    for (final part in text.split(','))
      if (part.trim().isNotEmpty && seen.add(part.trim().toLowerCase()))
        part.trim(),
  ];
}
