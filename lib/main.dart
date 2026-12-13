import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF167D62);
    return MaterialApp(
      title: 'LocaVenture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          surface: const Color(0xFFF7F8F5),
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const LocaVenturePage(),
    );
  }
}

class Wisata {
  Wisata({
    required this.nama,
    required this.kategori,
    required this.lokasi,
    required this.tiket,
    required this.deskripsi,
    required this.fotoUrl,
  });

  final String nama;
  final String kategori;
  final String lokasi;
  final String tiket;
  final String deskripsi;
  final String fotoUrl;
}

class LocaVenturePage extends StatefulWidget {
  const LocaVenturePage({super.key});

  @override
  State<LocaVenturePage> createState() => _LocaVenturePageState();
}

class _LocaVenturePageState extends State<LocaVenturePage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _tiketController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _fotoController = TextEditingController();
  final _kategori = ['Alam', 'Budaya', 'Kuliner', 'Keluarga'];
  late final TabController _tabController;

  final List<Wisata> _wisata = [
    Wisata(
      nama: 'Kebun Raya Cibodas',
      kategori: 'Alam',
      lokasi: 'Cipanas',
      tiket: 'Cek pengelola',
      deskripsi: 'Taman botani dengan udara sejuk di kaki Gunung Gede.',
      fotoUrl: '',
    ),
    Wisata(
      nama: 'Situs Gunung Padang',
      kategori: 'Budaya',
      lokasi: 'Campaka',
      tiket: 'Cek pengelola',
      deskripsi: 'Situs megalitikum yang menjadi tujuan wisata sejarah.',
      fotoUrl: '',
    ),
    Wisata(
      nama: 'Curug Citambur',
      kategori: 'Alam',
      lokasi: 'Pasirkuda',
      tiket: 'Cek pengelola',
      deskripsi: 'Air terjun dengan pemandangan alam khas Cianjur selatan.',
      fotoUrl: '',
    ),
    Wisata(
      nama: 'Taman Bunga Nusantara',
      kategori: 'Keluarga',
      lokasi: 'Sukaresmi',
      tiket: 'Cek pengelola',
      deskripsi: 'Taman rekreasi dengan beragam koleksi dan tema bunga.',
      fotoUrl: '',
    ),
  ];

  int _bottomIndex = 0;
  int _tabIndex = 0;
  int _selectedIndex = -1;
  String _selectedKategori = 'Alam';
  String _query = '';

  bool get _hasSelection => _selectedIndex >= 0 && _selectedIndex < _wisata.length;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  List<int> get _filteredIndexes => List<int>.generate(_wisata.length, (index) => index)
      .where((index) {
        final item = _wisata[index];
        final searchText =
            '${item.nama} ${item.kategori} ${item.lokasi}'.toLowerCase();
        return searchText.contains(_query.toLowerCase());
      })
      .toList();

  @override
  void dispose() {
    _tabController.dispose();
    _namaController.dispose();
    _lokasiController.dispose();
    _tiketController.dispose();
    _deskripsiController.dispose();
    _fotoController.dispose();
    super.dispose();
  }

  void _fillForm(Wisata item) {
    _namaController.text = item.nama;
    _lokasiController.text = item.lokasi;
    _tiketController.text = item.tiket;
    _deskripsiController.text = item.deskripsi;
    _fotoController.text = item.fotoUrl;
    _selectedKategori = item.kategori;
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _namaController.clear();
    _lokasiController.clear();
    _tiketController.clear();
    _deskripsiController.clear();
    _fotoController.clear();
    _selectedKategori = _kategori.first;
    _selectedIndex = -1;
  }

  void _selectItem(int index, {bool showForm = true}) {
    if (index < 0 || index >= _wisata.length) return;
    setState(() {
      _selectedIndex = index;
      _fillForm(_wisata[index]);
      if (showForm) {
        _tabIndex = 0;
        _tabController.animateTo(0);
      }
    });
  }

  void _saveItem() {
    if (!_formKey.currentState!.validate()) return;
    final isEditing = _hasSelection;
    final item = Wisata(
      nama: _namaController.text.trim(),
      kategori: _selectedKategori,
      lokasi: _lokasiController.text.trim(),
      tiket: _tiketController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      fotoUrl: _fotoController.text.trim(),
    );

    setState(() {
      if (_hasSelection) {
        _wisata[_selectedIndex] = item;
      } else {
        _wisata.add(item);
        _selectedIndex = _wisata.length - 1;
      }
      _fillForm(item);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isEditing ? 'Data wisata berhasil disimpan.' : 'Wisata ditambahkan.'),
      ),
    );
  }

  Future<void> _deleteItem() async {
    if (!_hasSelection) return;
    final nama = _wisata[_selectedIndex].nama;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus data wisata?'),
        content: Text('Data "$nama" akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _wisata.removeAt(_selectedIndex);
      _clearForm();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data wisata dihapus.')),
    );
  }

  Future<void> _search() async {
    final controller = TextEditingController(text: _query);
    final query = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cari wisata'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama, kategori, atau lokasi',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Hapus pencarian'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Cari'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (query == null || !mounted) return;
    setState(() {
      _query = query.trim();
      _tabIndex = 1;
      _tabController.animateTo(1);
    });
  }

  void _moveSelection(int offset) {
    if (_wisata.isEmpty) return;
    final nextIndex = _selectedIndex < 0
        ? (offset < 0 ? _wisata.length - 1 : 0)
        : (_selectedIndex + offset).clamp(0, _wisata.length - 1);
    _selectItem(nextIndex);
  }

  Widget _crudToolbar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _toolbarButton(
            Icons.first_page,
            'First',
            () {
              if (_wisata.isNotEmpty) _selectItem(0);
            },
          ),
          _toolbarButton(Icons.chevron_left, 'Prev', () => _moveSelection(-1)),
          _toolbarButton(Icons.chevron_right, 'Next', () => _moveSelection(1)),
          _toolbarButton(
            Icons.last_page,
            'Last',
            () {
              if (_wisata.isNotEmpty) _selectItem(_wisata.length - 1);
            },
          ),
          _toolbarButton(Icons.refresh, 'Refresh', () {
            setState(() {
              _clearForm();
              _query = '';
            });
          }),
          _toolbarButton(Icons.add, 'Tambah', () {
            setState(() {
              _clearForm();
              _tabIndex = 0;
              _tabController.animateTo(0);
            });
          }),
          _toolbarButton(
            Icons.delete_outline,
            'Hapus',
            _deleteItem,
            enabled: _hasSelection,
          ),
          _toolbarButton(Icons.search, 'Cari', _search),
        ],
      ),
    );
  }

  Widget _toolbarButton(
    IconData icon,
    String label,
    VoidCallback? onPressed, {
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: SizedBox(
        width: 58,
        child: IconButton(
          onPressed: enabled ? onPressed : null,
          tooltip: label,
          icon: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20),
              Text(label, style: const TextStyle(fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('LocaVenture', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(
              'Wisata Lokal Cianjur',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cari wisata',
            onPressed: _search,
            icon: const Icon(Icons.search),
          ),
          const SizedBox(width: 8),
        ],
        bottom: _bottomIndex == 0
            ? TabBar(
                  controller: _tabController,
                  onTap: (index) => setState(() => _tabIndex = index),
                tabs: const [
                  Tab(text: 'Data', icon: Icon(Icons.edit_note)),
                  Tab(text: 'List Data', icon: Icon(Icons.table_rows_outlined)),
                ],
              )
            : null,
      ),
      body: _bottomIndex == 0
          ? Column(
              children: [
                _crudToolbar(),
                Expanded(
                  child: IndexedStack(
                    index: _tabIndex,
                    children: [
                      _dataForm(),
                      _dataList(),
                    ],
                  ),
                ),
              ],
            )
          : const _ProfilePage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomIndex,
        onDestinationSelected: (index) => setState(() => _bottomIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _dataForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Text(
                  _hasSelection
                      ? 'Edit informasi wisata'
                      : 'Tambah informasi wisata',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kenalkan destinasi menarik yang ada di Cianjur.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  key: const ValueKey('namaWisata'),
                  controller: _namaController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama tempat wisata',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama wisata wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey(_selectedKategori),
                  initialValue: _selectedKategori,
                  decoration: const InputDecoration(
                    labelText: 'Kategori wisata',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: _kategori
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedKategori = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('lokasiWisata'),
                  controller: _lokasiController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Kecamatan / lokasi',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Lokasi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _tiketController,
                  decoration: const InputDecoration(
                    labelText: 'Informasi tiket / biaya',
                    hintText: 'Contoh: Gratis atau cek pengelola',
                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _deskripsiController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi wisata',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fotoController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL foto (opsional)',
                    hintText: 'https://...',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('saveWisata'),
                  onPressed: _saveItem,
                  icon: Icon(_hasSelection ? Icons.save_outlined : Icons.add),
                  label: Text(
                    _hasSelection ? 'Simpan Perubahan' : 'Simpan Data',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataList() {
    final indexes = _filteredIndexes;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Daftar wisata Cianjur',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            Text('${indexes.length} data'),
          ],
        ),
        if (_query.isNotEmpty) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              label: Text('Pencarian: $_query'),
              onDeleted: () => setState(() => _query = ''),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (indexes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                const Icon(Icons.search_off, size: 44),
                const SizedBox(height: 8),
                Text(_query.isEmpty ? 'Belum ada data wisata.' : 'Wisata tidak ditemukan.'),
              ],
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                showCheckboxColumn: false,
                columns: const [
                  DataColumn(label: Text('Nama Wisata')),
                  DataColumn(label: Text('Kategori')),
                  DataColumn(label: Text('Lokasi')),
                  DataColumn(label: Text('Tiket')),
                  DataColumn(label: Text('Aksi')),
                ],
                rows: indexes.map((index) {
                  final item = _wisata[index];
                  return DataRow(
                    selected: index == _selectedIndex,
                    onSelectChanged: (_) => _selectItem(index),
                    cells: [
                      DataCell(Text(item.nama)),
                      DataCell(Text(item.kategori)),
                      DataCell(Text(item.lokasi)),
                      DataCell(Text(item.tiket.isEmpty ? '-' : item.tiket)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit ${item.nama}',
                              onPressed: () => _selectItem(index),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Hapus ${item.nama}',
                              onPressed: () {
                                _selectItem(index, showForm: false);
                                _deleteItem();
                              },
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 24),
        CircleAvatar(
          radius: 42,
          backgroundColor: colorScheme.primaryContainer,
          child: Icon(Icons.explore, size: 42, color: colorScheme.primary),
        ),
        const SizedBox(height: 16),
        Text(
          'LocaVenture',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Aplikasi pengenalan wisata lokal di Kabupaten Cianjur.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 24),
        const Card(
          child: ListTile(
            leading: Icon(Icons.travel_explore),
            title: Text('Jelajahi Cianjur'),
            subtitle: Text('Temukan destinasi alam, budaya, kuliner, dan keluarga.'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Informasi'),
            subtitle: Text('Data tiket dan operasional sebaiknya dikonfirmasi ke pengelola.'),
          ),
        ),
      ],
    );
  }
}
