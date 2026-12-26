import 'package:flutter/material.dart';
import 'api.dart';
import 'form.dart';
import 'katalog.dart';
import 'main.dart';

const navy = Color(0xFF1B2433), brass = Color(0xFFB08D57), krem = Color(0xFFF6F5F2), garis = Color(0xFFE6E2DA);
const menu = [('Ringkasan', Icons.space_dashboard_outlined), ('Peminjaman', Icons.assignment_outlined), ('Daftar alat', Icons.inventory_2_outlined)];
const warnaStatus = {'menunggu': Color(0xFFB7791F), 'dipinjam': Color(0xFF2B5C8A), 'selesai': Color(0xFF2F6B4F), 'ditolak': Color(0xFF9B3B3B)};
TextStyle judul(double s, [Color c = navy]) => TextStyle(fontFamily: 'Georgia', fontFamilyFallback: const ['serif'], fontSize: s, color: c, fontWeight: FontWeight.w600);

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List books = [], loans = [];
  int halaman = 0;
  String saring = 'menunggu';

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    try {
      final hasil = await Future.wait([Api.send('GET', '/books'), Api.send('GET', '/loans')]);
      if (mounted) {
        setState(() {
          books = hasil[0];
          loans = hasil[1];
        });
      }
    } catch (e) {
      if (mounted) toast(context, e);
    }
  }

  int jumlah(String s) => loans.where((l) => l['status'] == s).length;

  Future<void> proses(Map l, String aksi, String label) async {
    final catatan = TextEditingController();
    final ya = await showDialog<bool>(
        context: context,
        builder: (x) => AlertDialog(title: Text('$label pinjaman ${l['nama']}?'), content: TextField(controller: catatan, decoration: const InputDecoration(labelText: 'Catatan untuk mahasiswa (opsional)')), actions: [
              TextButton(onPressed: () => Navigator.pop(x), child: const Text('Batal')),
              FilledButton(onPressed: () => Navigator.pop(x, true), child: Text(label)),
            ]));
    if (ya != true) return;
    try {
      await Api.send('POST', '/loans/${l['id']}/$aksi', {'catatan': catatan.text.trim()});
    } catch (e) {
      if (mounted) toast(context, e);
    }
    await muat();
  }

  Future<void> buka([Map? b]) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => BookForm(b)));
    await muat();
  }

  Future<void> keluar() async {
    try {
      await Api.send('POST', '/logout');
    } catch (_) {}
    Api.token = null;
    if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Katalog()), (_) => false);
  }

  Widget panel(Widget isi) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: garis), borderRadius: BorderRadius.circular(10)),
      child: isi);

  Widget pengajuan(Map l) {
    final warna = warnaStatus[l['status']] ?? navy;
    return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        CircleAvatar(backgroundColor: navy, foregroundColor: Colors.white, child: Text('${l['nama']}'.substring(0, 1).toUpperCase())),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l['nama'], style: judul(17)), Text('NIM ${l['nim']}, ${l['telepon']}')])),
        Text(l['status'], style: TextStyle(color: warna, fontWeight: FontWeight.w700)),
      ]),
      const Divider(height: 24, color: garis),
      Text(l['book']['judul'], style: judul(16)),
      Text('${l['mulai']} sampai ${l['kembali']}'),
      Text(l['keperluan'], style: const TextStyle(color: Colors.black54)),
      if (l['status'] == 'dipinjam' && l['minta_kembali'] != null)
        Text('Mahasiswa ingin mengembalikan sejak ${l['minta_kembali']}', style: const TextStyle(color: brass, fontWeight: FontWeight.w700)),
      if ((l['terlambat'] ?? 0) > 0) Text('Terlambat ${l['terlambat']} hari', style: const TextStyle(color: Color(0xFF9B3B3B))),
      if (l['status'] == 'menunggu' || l['status'] == 'dipinjam')
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Wrap(spacing: 10, children: [
            if (l['status'] == 'menunggu') ...[
              FilledButton(onPressed: () => proses(l, 'setuju', 'Setujui'), child: const Text('Setujui')),
              OutlinedButton(onPressed: () => proses(l, 'tolak', 'Tolak'), child: const Text('Tolak')),
            ] else
              FilledButton(onPressed: () => proses(l, 'kembali', 'Terima'), child: const Text('Terima pengembalian')),
          ]),
        ),
    ]));
  }

  List<Widget> ringkasan() => [
        Wrap(spacing: 12, children: [
          for (final (label, n) in [('Menunggu persetujuan', jumlah('menunggu')), ('Sedang dipinjam', jumlah('dipinjam')), ('Total alat', books.length), ('Selesai', jumlah('selesai'))])
            SizedBox(width: 200, child: panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$n', style: judul(36)), Container(width: 28, height: 2, color: brass), const SizedBox(height: 8), Text(label)]))),
        ]),
        const SizedBox(height: 16),
        Text('Perlu ditinjau', style: judul(20)),
        const SizedBox(height: 12),
        if (jumlah('menunggu') == 0) panel(const Text('Tidak ada pengajuan yang menunggu.')),
        for (final l in loans.where((l) => l['status'] == 'menunggu').take(3)) pengajuan(l),
      ];

  List<Widget> peminjaman() {
    final daftar = loans.where((l) => saring == 'semua' || l['status'] == saring).toList();
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final s in ['menunggu', 'dipinjam', 'selesai', 'ditolak', 'semua'])
          ChoiceChip(label: Text(s), selected: saring == s, onSelected: (_) => setState(() => saring = s)),
      ]),
      const SizedBox(height: 16),
      if (daftar.isEmpty) panel(const Text('Belum ada data di status ini.')),
      for (final l in daftar) pengajuan(l),
    ];
  }

  List<Widget> alat() => [
        Align(alignment: Alignment.centerLeft, child: FilledButton.icon(onPressed: () => buka(), icon: const Icon(Icons.add), label: const Text('Tambah alat'))),
        const SizedBox(height: 16),
        for (final b in books)
          panel(ListTile(contentPadding: EdgeInsets.zero, title: Text(b['judul'], style: judul(16)), subtitle: Text('${b['penulis']}, ${b['kategori']}, ${b['dipinjam'] == true ? 'dipinjam' : 'tersedia'}'), trailing: const Icon(Icons.edit_outlined), onTap: () => buka(b))),
      ];

  Widget samping(bool laci) => Material(
        color: navy,
        child: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 28, 20, 24), child: Text('Pinjam Alat', style: judul(22, Colors.white))),
            for (var i = 0; i < menu.length; i++)
              ListTile(
                selected: halaman == i,
                selectedColor: brass,
                textColor: Colors.white70,
                iconColor: Colors.white70,
                selectedTileColor: Colors.white10,
                leading: Icon(menu[i].$2),
                title: Text(menu[i].$1),
                trailing: i == 1 && jumlah('menunggu') > 0 ? Badge(label: Text('${jumlah('menunggu')}'), backgroundColor: brass) : null,
                onTap: () {
                  setState(() => halaman = i);
                  if (laci) Navigator.pop(context);
                },
              ),
            const Spacer(),
            ListTile(leading: const Icon(Icons.logout), title: const Text('Keluar'), textColor: Colors.white70, iconColor: Colors.white70, onTap: keluar),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Theme(
        data: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, surface: krem)),
        child: LayoutBuilder(builder: (context, ukuran) {
          final lebar = ukuran.maxWidth >= 720;
          final isi = RefreshIndicator(
            onRefresh: muat,
            child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(20), children: [ringkasan, peminjaman, alat][halaman]()),
          );
          return Scaffold(
            backgroundColor: krem,
            appBar: AppBar(backgroundColor: krem, title: Text(menu[halaman].$1, style: judul(24)), automaticallyImplyLeading: !lebar, actions: [IconButton(tooltip: 'Muat ulang', onPressed: muat, icon: const Icon(Icons.refresh))]),
            drawer: lebar ? null : Drawer(child: samping(true)),
            body: lebar ? Row(children: [SizedBox(width: 230, child: samping(false)), Expanded(child: isi)]) : isi,
          );
        }),
      );
}
