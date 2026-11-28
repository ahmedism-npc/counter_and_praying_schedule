import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../data/dummy_doa.dart';
import '../features/settings/providers/settings_provider.dart';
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
  String _selectedFilter = 'Semua';

  final List<String> _filterOptions = const [
    'Semua',
    'Favorit Saya',
    'Harian',
    'Ibadah',
    'Dzikir',
  ];

  final List<String> _kategoriOptions = const [
    'Harian',
    'Ibadah',
    'Dzikir',
  ];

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

  // Filter real-time berdasarkan kata kunci + Filter Chip (kategori / Favorit Saya)
  List<Doa> _getFilteredItems(SettingsProvider settings) {
    return _daftarDoa.where((item) {
      final isFav = settings.isDoaFavorit(item.id);
      if (_selectedFilter == 'Favorit Saya' && !isFav) {
        return false;
      } else if (_selectedFilter != 'Semua' &&
          _selectedFilter != 'Favorit Saya' &&
          item.kategori != _selectedFilter) {
        return false;
      }

      if (_kataKunci.isEmpty) return true;
      final query = _kataKunci.toLowerCase();
      return item.nama.toLowerCase().contains(query) ||
          item.kategori.toLowerCase().contains(query);
    }).toList();
  }

  // Form Modal/Dialog untuk Tambah atau Edit Doa (Khusus Role Admin)
  Future<void> _showDoaFormDialog({Doa? existingDoa}) async {
    final isEdit = existingDoa != null;
    final formData = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _DoaFormDialog(
        existingDoa: existingDoa,
        kategoriOptions: _kategoriOptions,
      ),
    );

    if (formData != null && mounted) {
      final nama = formData['nama']!;
      final kategori = formData['kategori']!;
      final arab = formData['arab']!;
      final arti = formData['arti']!;

      setState(() {
        if (isEdit) {
          existingDoa.nama = nama;
          existingDoa.kategori = kategori;
          existingDoa.arab = arab;
          existingDoa.arti = arti;
        } else {
          final id = 'D${DateTime.now().millisecondsSinceEpoch}';
          _daftarDoa.insert(
            0,
            Doa(
              id: id,
              nama: nama,
              arab: arab,
              arti: arti,
              kategori: kategori,
            ),
          );
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Doa "$nama" berhasil diperbarui.'
                : 'Doa "$nama" berhasil ditambahkan!',
          ),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _hapusDoa(Doa item) {
    setState(() {
      // Hapus berdasarkan ID, BUKAN index hasil filter (Solusi Jebakan #3)
      _daftarDoa.removeWhere((p) => p.id == item.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.nama} dihapus'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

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
                style: const TextStyle(fontSize: 22, height: 1.8),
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

  Widget _kartuItem(Doa item, SettingsProvider settings) {
    final isFav = settings.isDoaFavorit(item.id);
    final isAdmin = settings.isAdmin;

    return Card(
      key: ValueKey(item.id), // Solusi Jebakan #3
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade50,
          foregroundColor: AppColors.primary,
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
              visualDensity: VisualDensity.compact,
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : null,
              ),
              tooltip: isFav ? 'Hapus dari Favorit' : 'Tandai Favorit',
              onPressed: () {
                settings.triggerHaptic();
                settings.toggleFavoriteDoa(item.id);
              },
            ),
            if (isAdmin) ...[
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit Doa',
                onPressed: () => _showDoaFormDialog(existingDoa: item),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                tooltip: 'Hapus Doa',
                onPressed: () => _hapusDoa(item),
              ),
            ],
          ],
        ),
        onTap: () => _tampilkanDetailDoa(item),
      ),
    );
  }

  Widget _bangunDaftar(List<Doa> items, SettingsProvider settings) {
    if (items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 8),
            Text('Doa tidak ditemukan', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80), // Ruang agar item terakhir tidak tertutup FAB
      itemCount: items.length,
      itemBuilder: (context, index) => _kartuItem(items[index], settings),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final items = _getFilteredItems(settings);
    final isAdmin = settings.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text('Kumpulan Doa & Dzikir (${items.length})'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: Icon(
                isAdmin ? Icons.admin_panel_settings : Icons.person,
                size: 16,
                color: isAdmin ? Colors.amber.shade900 : AppColors.primary,
              ),
              label: Text(
                isAdmin ? 'Admin' : 'User',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              backgroundColor: isAdmin ? Colors.amber.shade100 : Colors.teal.shade50,
              tooltip: 'Ganti Mode Role (User / Admin)',
              onPressed: () {
                settings.toggleUserRole();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      settings.isAdmin
                          ? 'Beralih ke Mode Admin'
                          : 'Beralih ke Mode User',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => _showDoaFormDialog(),
              tooltip: 'Tambah Doa Baru',
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          // Banner Indikator Mode Admin
          if (isAdmin)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.amber.withValues(alpha: 0.18),
              child: Row(
                children: [
                  Icon(Icons.admin_panel_settings, size: 18, color: Colors.amber.shade900),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mode Admin Aktif — Kelola Master Doa',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _cariC,
              onChanged: (val) => setState(() => _kataKunci = val.trim()),
              decoration: const InputDecoration(
                hintText: 'Cari doa atau kategori...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),

          // Filter Chip Horizontal (Slide 19: SizedBox(height: ...) + ListView.separated)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _filterOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final label = _filterOptions[index];
                final selected = _selectedFilter == label;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : null,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedFilter = label);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 4),

          // Daftar ListView Dinamis (Solusi Jebakan #1: dibungkus Expanded)
          Expanded(
            child: _bangunDaftar(items, settings),
          ),
        ],
      ),
    );
  }
}

class _DoaFormDialog extends StatefulWidget {
  final Doa? existingDoa;
  final List<String> kategoriOptions;

  const _DoaFormDialog({
    required this.existingDoa,
    required this.kategoriOptions,
  });

  @override
  State<_DoaFormDialog> createState() => _DoaFormDialogState();
}

class _DoaFormDialogState extends State<_DoaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaC;
  late final TextEditingController _arabC;
  late final TextEditingController _artiC;
  late String _kategori;

  @override
  void initState() {
    super.initState();
    _namaC = TextEditingController(text: widget.existingDoa?.nama ?? '');
    _arabC = TextEditingController(text: widget.existingDoa?.arab ?? '');
    _artiC = TextEditingController(text: widget.existingDoa?.arti ?? '');
    _kategori = widget.existingDoa != null &&
            widget.kategoriOptions.contains(widget.existingDoa!.kategori)
        ? widget.existingDoa!.kategori
        : widget.kategoriOptions.first;
  }

  @override
  void dispose() {
    _namaC.dispose();
    _arabC.dispose();
    _artiC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingDoa != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit Master Doa' : 'Tambah Doa Baru'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _namaC,
                decoration: const InputDecoration(
                  labelText: 'Nama Doa *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Nama doa wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _kategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori *',
                  border: OutlineInputBorder(),
                ),
                items: widget.kategoriOptions
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _kategori = val);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _arabC,
                textAlign: TextAlign.right,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Teks Arab *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Teks Arab wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _artiC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Arti / Terjemahan *',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Arti doa wajib diisi' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.pop(context, {
                'nama': _namaC.text.trim(),
                'kategori': _kategori,
                'arab': _arabC.text.trim(),
                'arti': _artiC.text.trim(),
              });
            }
          },
          child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah'),
        ),
      ],
    );
  }
}
