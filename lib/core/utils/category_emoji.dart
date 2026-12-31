/// Emoji untuk kategori bawaan. Kategori buatan sendiri memakai label.
String categoryEmoji(String name) => switch (name) {
      'Makan & Minum' => '🍜',
      'Transportasi' => '🛵',
      'Kebutuhan Kos' => '🏠',
      'Kuliah' => '🎓',
      'Kuota & Internet' => '📶',
      'Hiburan' => '🎬',
      'Tagihan' => '🧾',
      'Lainnya' => '✨',
      'Uang Saku' => '💸',
      'Gaji / Freelance' => '💼',
      _ => '🏷️',
    };

/// Nama pendek untuk kotak dan grafik yang sempit.
String categoryShortName(String name) => switch (name) {
      'Makan & Minum' => 'Makan',
      'Transportasi' => 'Transport',
      'Kebutuhan Kos' => 'Kos',
      'Kuota & Internet' => 'Kuota',
      'Gaji / Freelance' => 'Gaji',
      _ => name,
    };

/// Tagihan dan target tidak menyimpan ikon, jadi ditebak dari namanya.
String billEmoji(String name) => _guess(name, const {
      'kos': '🏠',
      'kontrakan': '🏠',
      'listrik': '⚡',
      'air': '💧',
      'wifi': '📶',
      'internet': '📶',
      'kuota': '📶',
      'kuliah': '🎓',
      'ukt': '🎓',
    }, '🧾');

String goalEmoji(String name) => _guess(name, const {
      'laptop': '💻',
      'hp': '📱',
      'motor': '🛵',
      'libur': '🎒',
      'liburan': '🎒',
    }, '🎯');

/// Mencocokkan kata utuh, supaya "air" tidak cocok dengan "cair".
String _guess(String name, Map<String, String> words, String fallback) {
  for (final word in name.toLowerCase().split(RegExp('[^a-z]+'))) {
    final emoji = words[word];
    if (emoji != null) return emoji;
  }
  return fallback;
}
