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
