import 'package:flutter/material.dart';
import '../data/dummy_doa.dart';
import '../models/doa.dart';

class DoaPage extends StatefulWidget {
  const DoaPage({super.key});

  @override
  State<DoaPage> createState() => _DoaPageState();
}

class _DoaPageState extends State<DoaPage> {
  // Salin data dummy ke state lokal agar aman dimodifikasi
  late final List<Doa> _daftarDoa;
  final TextEditingController _cariC = TextEditingController();
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    _daftarDoa = List.from(dummyDoa);
  }

  @override
  void dispose() {
    _cariC.dispose();
    super.dispose();
  }

  // Langkah 4a — Filter data dengan .where() (case-insensitive)
  List<Doa> get _hasilFilter {
    if (_kataKunci.isEmpty) return _daftarDoa;
    final query = _kataKunci.toLowerCase();
    return _daftarDoa.where((p) {
      return p.nama.toLowerCase().contains(query) ||
          p.kategori.toLowerCase().contains(query);
    }).toList();
  }

  // Langkah 4b — Aksi Dinamis: Tambah Doa Dummy
  void _tambahDoaDummy() {
    final nomor = _daftarDoa.length + 1;
    setState(() {
      _daftarDoa.insert(
        0,
        Doa(
          id: 'D$nomor',
          nama: 'Doa Memohon Ilmu Berkah #$nomor',
          arab: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا طَيِّبًا وَعَمَلًا مُتَقَبَّلًا',
          arti: 'Ya Allah, sesungguhnya aku memohon kepada-Mu ilmu yang bermanfaat, rezeki yang baik, dan amalan yang diterima.',
          kategori: 'Harian',
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Doa baru #$nomor berhasil ditambahkan ke daftar!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Langkah 4b — Aksi Dinamis: Toggle Status Favorit
  void _toggleFavorit(Doa item) {
    setState(() => item.isFavorit = !item.isFavorit);
  }

  // Langkah 4b — Aksi Dinamis: Hapus Doa berdasarkan ID
  void _hapusDoa(Doa item) {
    setState(() {
      // Hapus berdasarkan ID/object, BUKAN index hasil filter (Solusi Jebakan #3)
      _daftarDoa.removeWhere((p) => p.id == item.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.nama} dihapus'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Dialog Tampilan Detail Lafadz Arab & Arti
  void _tampilkanDetailDoa(Doa item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Kategori: ${item.kategori}',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.teal),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                item.arab,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 22, height: 1.8, fontFamily: 'Arabic'),
              ),
              const SizedBox(height: 14),
              const Text('Artinya:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(item.arti, style: const TextStyle(fontSize: 14, height: 1.4)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // Langkah 5 — Widget Kartu Item Dinamis
  Widget _kartuItem(Doa item) {
    return Card(
      key: ValueKey(item.id), // Solusi Jebakan #3
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade50,
          foregroundColor: const Color(0xFF065F46),
          child: Text(
            item.kategori.isNotEmpty ? item.kategori[0] : 'D',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          item.nama,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${item.kategori} · ${item.arti}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min, // Solusi Jebakan #2: WAJIB min di trailing ListTile!
          children: [
            IconButton(
              icon: Icon(
                item.isFavorit ? Icons.favorite : Icons.favorite_border,
                color: item.isFavorit ? Colors.red : null,
              ),
              tooltip: item.isFavorit ? 'Hapus dari Favorit' : 'Tandai Favorit',
              onPressed: () => _toggleFavorit(item),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus Doa',
              onPressed: () => _hapusDoa(item),
            ),
          ],
        ),
        onTap: () => _tampilkanDetailDoa(item),
      ),
    );
  }

  // Langkah 5 — Tangani Empty State & Render ListView.builder
  Widget _bangunDaftar(List<Doa> items) {
    if (items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 8),
            Text('Doa tidak ditemukan', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80), // Ruang agar item terakhir tidak tertutup FAB
      itemCount: items.length,
      itemBuilder: (context, index) => _kartuItem(items[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _hasilFilter;

    return Scaffold(
      appBar: AppBar(
        title: Text('Kumpulan Doa & Dzikir (${items.length})'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahDoaDummy,
        tooltip: 'Tambah Doa Baru',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _cariC,
              onChanged: (val) => setState(() => _kataKunci = val.trim()),
              decoration: const InputDecoration(
                hintText: 'Cari doa atau kategori...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _bangunDaftar(items), // Solusi Jebakan #1: WAJIB pakai Expanded!
          ),
        ],
      ),
    );
  }
}
