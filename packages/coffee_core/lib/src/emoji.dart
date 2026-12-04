// packages/coffee_core/lib/src/emoji.dart
// Emoji dekoratif yang dipakai bersama oleh app kasir & web admin (tema "Sky Café").

/// Emoji untuk menu berdasarkan nama, lalu kategori sebagai cadangan.
String menuEmoji(String name, {String? category}) {
  final n = name.toLowerCase();
  const rules = <(List<String>, String)>[
    (['croissant'], '🥐'),
    (['roti', 'toast', 'sandwich', 'burger'], '🍞'),
    (['cake', 'kue', 'brownies'], '🍰'),
    (['donat', 'donut'], '🍩'),
    (['cookie', 'biskuit'], '🍪'),
    (['kentang', 'fries'], '🍟'),
    (['nasi', 'mie', 'noodle'], '🍜'),
    (['matcha', 'green tea', 'teh', 'tea'], '🍵'),
    (['coklat', 'cokelat', 'chocolate', 'choco'], '🍫'),
    (['kopi', 'coffee', 'espresso', 'americano', 'latte', 'cappuccino', 'mocha', 'macchiato'], '☕'),
    (['susu', 'milk'], '🥛'),
    (['jus', 'juice', 'lemon', 'soda'], '🧃'),
  ];
  for (final (words, emoji) in rules) {
    if (words.any(n.contains)) return emoji;
  }
  return categoryEmoji(category ?? '');
}

/// Emoji untuk kategori menu.
String categoryEmoji(String category) {
  final c = category.toLowerCase();
  if (c.contains('non')) return '🧋';
  if (c.contains('coffee') || c.contains('kopi')) return '☕';
  if (c.contains('tea') || c.contains('teh')) return '🍵';
  if (c.contains('snack') || c.contains('makan') || c.contains('food') || c.contains('dessert')) return '🥐';
  return '🍽️';
}

/// Emoji untuk kategori pengeluaran (lihat [expenseCategories]).
String expenseCategoryEmoji(String category) => switch (category) {
      'Bahan Baku' => '🥛',
      'Gaji' => '👛',
      'Sewa' => '🏠',
      'Listrik & Air' => '💡',
      'Operasional' => '🧹',
      'Marketing' => '📣',
      'Peralatan' => '🛠️',
      _ => '✨',
    };
