class Doa {
  final String id;
  final String nama;
  final String arab;
  final String arti;
  final String kategori;
  bool isFavorit;

  Doa({
    required this.id,
    required this.nama,
    required this.arab,
    required this.arti,
    required this.kategori,
    this.isFavorit = false,
  });
}
