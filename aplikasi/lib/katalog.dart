import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';
import 'cara.dart';
import 'cerita.dart';
import 'hero.dart';
import 'main.dart';
import 'pinjam.dart';
import 'sampul.dart';


final tema = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B2433), primary: const Color(0xFF1B2433), surface: const Color(0xFFF7F5F2)));


class Katalog extends StatefulWidget {
  const Katalog({super.key});
  @override
  State<Katalog> createState() => _KatalogState();
}

class _KatalogState extends State<Katalog> {
  List<Map> books = [];
  Map<String, dynamic> saya = {};
  String? error;
  bool loading = true, hanyaTersedia = false;
  String q = '', kategori = 'Semua', urut = 'Terbaru';
  int halaman = 0;
  String saringFav = 'Semua';
  final kunciCara = GlobalKey(), kunciAlat = GlobalKey();

  int ulang = 0; // mengosongkan kotak cari

  void gulir(GlobalKey k) {
    setState(() {
      if (q.isNotEmpty) ulang++;
      halaman = 0;
      q = '';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = k.currentContext;
      if (c != null) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 500));
    });
  }

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    try {
      final p = await SharedPreferences.getInstance();
      saya = jsonDecode(p.getString('catatan_alat') ?? '{}');
      for (final id in p.getStringList('favorit') ?? <String>[]) {
        data(id)['suka'] = true;
      }
      await p.remove('favorit');
      await simpan();
      books = List<Map>.from(await Api.send('GET', '/katalog'));
      error = null;
    } catch (e) {
      error = '$e';
    }
    if (mounted) setState(() => loading = false);
  }

  Map data(Object id) => saya.putIfAbsent('$id', () => <String, dynamic>{});
  Future<void> simpan() async => (await SharedPreferences.getInstance()).setString('catatan_alat', jsonEncode(saya));

  Future<void> aturServer() async {
    final c = TextEditingController(text: Api.server);
    final baru = await showDialog<String>(
        context: context,
        builder: (x) => AlertDialog(title: const Text('Alamat server'), content: TextField(controller: c), actions: [
              FilledButton(onPressed: () => Navigator.pop(x, c.text.trim()), child: const Text('Simpan')),
            ]));
    if (baru == null) return;
    Api.server = baru.replaceAll(RegExp(r'/+$'), '');
    (await SharedPreferences.getInstance()).setString('server', Api.server);
    await muat();
  }

  void detail(Map b) {
    final d = data(b['id']);
    void ubah(StateSetter s, String k, Object? v) {
      s(() => d[k] = v);
      setState(() {});
      simpan();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (x) => Theme(data: tema, child: StatefulBuilder(
        builder: (x, s) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 0, 24, MediaQuery.viewInsetsOf(x).bottom + 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: Sampul(b, lebar: 140)),
            const SizedBox(height: 16),
            Text(b['judul'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            Text('${b['penulis']}, ${b['tahun']}', textAlign: TextAlign.center),
            Text('${b['kategori']}, ${b['dipinjam'] == true ? 'sedang dipinjam' : 'tersedia'}', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text(b['sinopsis'] ?? 'Belum ada keterangan.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: b['dipinjam'] == true
                  ? null
                  : () async {
                      Navigator.pop(x);
                      if (!await siapkanSesi()) {
                        if (!mounted) return;
                        final masuk = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const LoginMhs()));
                        if (masuk != true) return;
                      }
                      if (!mounted) return;
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => FormPinjam(b)));
                      await muat();
                    },
              icon: const Icon(Icons.assignment_add),
              label: Text(b['dipinjam'] == true ? 'Sedang dipinjam' : 'Pinjam alat ini'),
            ),
            const SizedBox(height: 8),
            Center(child: FilterChip(label: const Text('Favorit'), selected: d['suka'] == true, onSelected: (v) => ubah(s, 'suka', v))),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 1; i <= 5; i++)
                IconButton(tooltip: '$i bintang', color: indigo, icon: Icon(i <= (d['nilai'] ?? 0) ? Icons.star : Icons.star_border), onPressed: () => ubah(s, 'nilai', i)),
            ]),
            TextFormField(initialValue: d['catatan'], maxLines: 3, onChanged: (v) => ubah(s, 'catatan', v), decoration: const InputDecoration(labelText: 'Catatan pribadi')),
          ]),
        ),
      )),
    );
  }

  Widget besar(String t) => Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 8), child: Text(t, style: const TextStyle(fontSize: 38, height: 1.05, fontWeight: FontWeight.w600, color: ink)));

  List<Widget> jelajah() {
    final list = books.where((b) => (kategori == 'Semua' || b['kategori'] == kategori) && (!hanyaTersedia || b['dipinjam'] != true) && '${b['judul']} ${b['penulis']}'.toLowerCase().contains(q.toLowerCase())).toList();
    if (urut == 'Nama') list.sort((a, b) => '${a['judul']}'.compareTo('${b['judul']}'));
    if (urut == 'Tahun') list.sort((a, b) => (b['tahun'] as int).compareTo(a['tahun'] as int));
    return [
      if (q.isEmpty)
        Hero3(alat: books, keCara: () => gulir(kunciCara), keAlat: () => gulir(kunciAlat)),
      if (q.isEmpty) KeyedSubtree(key: kunciCara, child: const CaraKerja()),
      SizedBox(key: kunciAlat, height: 8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Row(children: [
          for (final k in {'Semua', ...books.map((b) => b['kategori'] as String)})
            Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(k), selected: k == kategori, onSelected: (_) => setState(() => kategori = k))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          FilterChip(label: const Text('Tersedia saja'), selected: hanyaTersedia, onSelected: (v) => setState(() => hanyaTersedia = v)),
          const Spacer(),
          DropdownButton(value: urut, underline: const SizedBox(), items: [for (final u in ['Terbaru', 'Nama', 'Tahun']) DropdownMenuItem(value: u, child: Text(u))], onChanged: (v) => setState(() => urut = v!)),
        ]),
      ),
      if (list.isEmpty)
        const Padding(padding: EdgeInsets.all(20), child: Text('Tidak ada alat yang cocok.'))
      else
        Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(builder: (context, ukuran) {
            final kolom = (ukuran.maxWidth / 220).floor().clamp(2, 5);
            final lebar = (ukuran.maxWidth - 14 * (kolom - 1)) / kolom - 0.5;
            return Wrap(spacing: 14, runSpacing: 14, children: [
              for (final b in list) GestureDetector(onTap: () => detail(b), child: Sampul(b, lebar: lebar)),
            ]);
          }),
        ),
      if (q.isEmpty) const Cerita(),
    ];
  }

  List<Widget> rakSaya() {
    final fav = books.where((b) => data(b['id'])['suka'] == true).toList();
    bool cocok(Map b, String s) => s == 'Semua' || (s == 'Dipinjam') == (b['dipinjam'] == true);
    const hijau = Color(0xFF2F6B4F), cokelat = Color(0xFF9B5B2A);
    return [
      besar('Daftar saya'),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Row(children: [
          for (final s in ['Semua', 'Tersedia', 'Dipinjam'])
            Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text('$s (${fav.where((b) => cocok(b, s)).length})'), selected: saringFav == s, onSelected: (_) => setState(() => saringFav = s))),
        ]),
      ),
      if (fav.isEmpty)
        const Padding(padding: EdgeInsets.all(24), child: Text('Belum ada favorit. Buka sebuah alat di Jelajah, lalu tekan Favorit.'))
      else if (!fav.any((b) => cocok(b, saringFav)))
        const Padding(padding: EdgeInsets.all(24), child: Text('Tidak ada favorit dengan status ini.')),
      for (final b in fav.where((b) => cocok(b, saringFav)))
        Card(
          color: Colors.white,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => detail(b),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Sampul(b, lebar: 72),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${b['judul']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      Text('${b['penulis']}, ${b['kategori']}', style: const TextStyle(color: Colors.black54)),
                      const SizedBox(height: 8),
                      Text(b['dipinjam'] == true ? 'Sedang dipinjam' : 'Tersedia, ketuk untuk meminjam', style: TextStyle(color: b['dipinjam'] == true ? cokelat : hijau, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'Hapus dari favorit',
                    color: cokelat,
                    icon: const Icon(Icons.favorite),
                    onPressed: () {
                      setState(() => data(b['id'])['suka'] = false);
                      simpan();
                    },
                  ),
                ]),
              ),
              Container(height: 4, color: b['dipinjam'] == true ? cokelat : hijau),
            ]),
          ),
        ),
    ];
  }

  List<Widget> progres() => [besar('Akun saya'), const Riwayat()];

  @override
  Widget build(BuildContext context) => Theme(data: tema, child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [lilac, Color(0xFFF7F5F2)])),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: double.infinity),
                child: RefreshIndicator(
                  onRefresh: muat,
                  child: ListView(cacheExtent: 4000, padding: EdgeInsets.zero, children: [
                    if (loading)
                      const Center(child: CircularProgressIndicator())
                    else if (error != null) ...[
                      Padding(padding: const EdgeInsets.all(20), child: Text(error!)),
                      TextButton(onPressed: aturServer, child: const Text('Atur alamat server')),
                      TextButton(onPressed: muat, child: const Text('Coba lagi')),
                    ] else
                      ...[jelajah, rakSaya, progres][halaman]().map((w) => w is Hero3 || w is KeyedSubtree || w is Cerita
                          ? w
                          : Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: SizedBox(width: double.infinity, child: w)))),
                  ]),
                ),
              ),
            ),
          ),
        ),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(MediaQuery.sizeOf(context).width >= 900 ? 68 : 122),
          child: NavAtas(
            key: ValueKey(ulang),
            halaman: halaman,
            pindah: (i) => setState(() => halaman = i),
            cari: q,
            ubahCari: (v) => setState(() {
              q = v;
              halaman = 0;
            }),
            keCara: () => gulir(kunciCara),
            keAlat: () => gulir(kunciAlat),
            admin: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Login())),
          ),
        ),
              ));
}