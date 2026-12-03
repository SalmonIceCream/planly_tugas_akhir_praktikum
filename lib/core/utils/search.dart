/// True bila semua kata di [query] muncul (tanpa peduli huruf besar/kecil)
/// di salah satu [fields]. Query kosong cocok dengan semuanya.
bool matchesQuery(String query, Iterable<String> fields) {
  final hay = fields.join(' ').toLowerCase();
  return query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .every(hay.contains);
}