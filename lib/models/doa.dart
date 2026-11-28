class Doa {
  final String id;
  String nama;
  String arab;
  String arti;
  String kategori;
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
