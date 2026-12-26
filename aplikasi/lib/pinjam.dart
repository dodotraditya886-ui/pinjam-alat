import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';
import 'main.dart';

const ketentuan = 'Maksimal 7 hari dan 2 pinjaman per NIM. Berlaku setelah disetujui admin, bawa KTM. Terlambat didenda Rp5.000 per hari. Kerusakan atau kehilangan ditanggung peminjam.';
String tgl(DateTime d) => d.toIso8601String().substring(0, 10);

class FormPinjam extends StatefulWidget {
  const FormPinjam(this.alat, {super.key});
  final Map alat;
  @override
  State<FormPinjam> createState() => _FormPinjamState();
}

class _FormPinjamState extends State<FormPinjam> {
  final kunci = GlobalKey<FormState>();
  final isi = {for (final k in ['telepon', 'keperluan']) k: TextEditingController()};
  DateTime mulai = DateTime.now(), kembali = DateTime.now().add(const Duration(days: 1));
  bool setuju = false, kirim = false;

  Future<void> pilih(bool ambil) async {
    final awal = ambil ? DateTime.now() : mulai;
    final d = await showDatePicker(context: context, initialDate: ambil ? mulai : kembali, firstDate: awal, lastDate: awal.add(Duration(days: ambil ? 14 : 7)));
    if (d == null) return;
    setState(() {
      if (ambil) {
        mulai = d;
        kembali = d.add(const Duration(days: 1));
      } else {
        kembali = d;
      }
    });
  }

  Future<void> ajukan() async {
    if (!kunci.currentState!.validate()) return;
    if (!setuju) return toast(context, 'Centang persetujuan ketentuan dulu.');
    setState(() => kirim = true);
    try {
      final hasil = await Api.send('POST', '/pinjam', {for (final e in isi.entries) e.key: e.value.text.trim(), 'book_id': widget.alat['id'], 'mulai': tgl(mulai), 'kembali': tgl(kembali), 'setuju': true});
      if (!mounted) return;
      await showDialog(context: context, builder: (x) => AlertDialog(title: const Text('Pengajuan terkirim'), content: SelectableText('Kode pinjam: ${hasil['kode']}\nTunggu persetujuan admin.'), actions: [FilledButton(onPressed: () => Navigator.pop(x), child: const Text('Selesai'))]));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        toast(context, e);
        setState(() => kirim = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('Pinjam ${widget.alat['judul']}')),
        body: Form(
          key: kunci,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final (k, label) in [('telepon', 'Nomor telepon'), ('keperluan', 'Keperluan (minimal 10 huruf)')])
                Padding(padding: const EdgeInsets.only(bottom: 12), child: TextFormField(controller: isi[k], decoration: InputDecoration(labelText: label), validator: (v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null)),
              ListTile(leading: const Icon(Icons.event), title: const Text('Tanggal ambil'), trailing: Text(tgl(mulai)), onTap: () => pilih(true)),
              ListTile(leading: const Icon(Icons.event_available), title: const Text('Tanggal kembali'), trailing: Text(tgl(kembali)), onTap: () => pilih(false)),
              CheckboxListTile(value: setuju, onChanged: (v) => setState(() => setuju = v!), title: const Text('Saya setuju'), subtitle: const Text(ketentuan)),
              const SizedBox(height: 12),
              FilledButton(onPressed: kirim ? null : ajukan, child: const Text('Ajukan pinjaman')),
            ]),
          ),
        ),
      );
}

Future<bool> siapkanSesi() async {
  Api.token = (await SharedPreferences.getInstance()).getString('mhs_token');
  return Api.token != null;
}

Future<void> hapusSesi() async {
  await (await SharedPreferences.getInstance()).remove('mhs_token');
  Api.token = null;
}

class LoginMhs extends StatefulWidget {
  const LoginMhs({super.key});
  @override
  State<LoginMhs> createState() => _LoginMhsState();
}

class _LoginMhsState extends State<LoginMhs> {
  final kunci = GlobalKey<FormState>();
  final isi = {for (final k in ['nama', 'nim', 'email', 'password']) k: TextEditingController()};
  bool baru = false, sibuk = false;

  Future<void> kirim() async {
    if (!kunci.currentState!.validate()) return;
    setState(() => sibuk = true);
    try {
      final r = await Api.send('POST', baru ? '/daftar' : '/masuk', {for (final e in isi.entries) e.key: e.value.text.trim()});
      final p = await SharedPreferences.getInstance();
      await p.setString('mhs_token', r['token']);
      await p.setString('mhs_nama', '${r['nama']} (${r['nim']})');
      Api.token = r['token'];
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, e);
        setState(() => sibuk = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(baru ? 'Daftar mahasiswa' : 'Masuk mahasiswa')),
        body: Form(
          key: kunci,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const Icon(Icons.school, size: 64, color: pine),
            const SizedBox(height: 16),
            for (final (k, label) in [if (baru) ('nama', 'Nama lengkap'), if (baru) ('nim', 'NIM (8 sampai 15 angka)'), ('email', 'Email'), ('password', baru ? 'Password (minimal 8)' : 'Password')])
              Padding(padding: const EdgeInsets.only(bottom: 12), child: TextFormField(key: ValueKey(k), controller: isi[k], obscureText: k == 'password', decoration: InputDecoration(labelText: label), validator: (v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null)),
            FilledButton(onPressed: sibuk ? null : kirim, child: Text(baru ? 'Daftar' : 'Masuk')),
            TextButton(onPressed: () => setState(() => baru = !baru), child: Text(baru ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar')),
          ]),
        ),
      );
}

class Riwayat extends StatefulWidget {
  const Riwayat({super.key});
  @override
  State<Riwayat> createState() => _RiwayatState();
}

class _RiwayatState extends State<Riwayat> {
  late Future<List<Map>?> data = ambil();
  String nama = '';

  /// null berarti belum masuk.
  Future<List<Map>?> ambil() async {
    if (!await siapkanSesi()) return null;
    nama = (await SharedPreferences.getInstance()).getString('mhs_nama') ?? '';
    try {
      return List<Map>.from(await Api.send('GET', '/riwayat'));
    } catch (e) {
      if (!'$e'.contains('Unauthenticated')) rethrow;
      await hapusSesi();
      return null;
    }
  }

  void segarkan() => setState(() {
        data = ambil();
      });

  static const gelap = Color(0xFF2A1A12), jingga = Color(0xFFD65A00);
  static const gaya = {
    'menunggu': (Color(0xFFB7791F), Icons.hourglass_top, 'Menunggu persetujuan', 0),
    'dipinjam': (Color(0xFF1F6F8B), Icons.backpack, 'Sedang kamu pakai', 1),
    'selesai': (Color(0xFF2F7D4F), Icons.verified, 'Sudah dikembalikan', 2),
    'ditolak': (Color(0xFFA33A3A), Icons.block, 'Pengajuan ditolak', 0),
  };

  String sisa(Map l) {
    if (l['status'] != 'dipinjam') return 'Batas ${l['kembali']}';
    if ((l['terlambat'] ?? 0) > 0) return 'Terlambat ${l['terlambat']} hari';
    final n = DateTime.now();
    final hari = DateTime.parse(l['kembali']).difference(DateTime(n.year, n.month, n.day)).inDays;
    return hari <= 0 ? 'Kembalikan hari ini' : 'Sisa $hari hari lagi';
  }

  Widget tiket(Map l) {
    final (warna, ikon, label, tahap) = gaya[l['status']] ?? gaya['menunggu']!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 6))]),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: warna,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(children: [
            Icon(ikon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${l['alat']}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: gelap)),
            const SizedBox(height: 4),
            Text(sisa(l), style: TextStyle(color: warna, fontWeight: FontWeight.w600)),
            if (l['status'] != 'ditolak') ...[
              const SizedBox(height: 16),
              Row(children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Column(children: [
                      Container(height: 6, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(color: i <= tahap ? warna : const Color(0xFFEDE7E2), borderRadius: BorderRadius.circular(3))),
                      const SizedBox(height: 6),
                      Text(['Diajukan', 'Dipinjam', 'Kembali'][i], style: TextStyle(fontSize: 11, color: i <= tahap ? gelap : Colors.black38)),
                    ]),
                  ),
              ]),
            ],
            if ('${l['catatan'] ?? ''}'.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text('Catatan admin: ${l['catatan']}')),
            if ((l['denda'] ?? 0) > 0) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Denda Rp${l['denda']}', style: const TextStyle(color: Color(0xFFA33A3A), fontWeight: FontWeight.w700))),
            if (l['status'] == 'dipinjam')
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: l['minta_kembali'] != null
                    ? const Text('Pengembalian diajukan. Serahkan alat ke admin.', style: TextStyle(fontWeight: FontWeight.w600))
                    : FilledButton.icon(onPressed: () => kembalikan(l), icon: const Icon(Icons.assignment_return), label: const Text('Kembalikan sekarang')),
              ),
            const Divider(height: 28),
            Row(children: [
              const Text('Kode pinjam  ', style: TextStyle(color: Colors.black45)),
              SelectableText('${l['kode']}', style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget profil(List<Map> daftar) {
    int n(String s) => daftar.where((l) => l['status'] == s).length;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: gelap, borderRadius: BorderRadius.circular(28)),
      child: Column(children: [
        Row(children: [
          CircleAvatar(radius: 28, backgroundColor: jingga, child: Text(nama.isEmpty ? '?' : nama[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800))),
          const SizedBox(width: 14),
          Expanded(child: Text(nama.replaceFirst(' (', '\nNIM ').replaceFirst(')', ''), style: const TextStyle(color: Colors.white, fontSize: 17, height: 1.4))),
          IconButton(tooltip: 'Keluar', color: Colors.white70, icon: const Icon(Icons.logout), onPressed: keluar),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          for (final (s, t) in [('menunggu', 'Menunggu'), ('dipinjam', 'Dipakai'), ('selesai', 'Selesai')])
            Expanded(child: Column(children: [
              Text('${n(s)}', style: const TextStyle(color: Color(0xFFFFB27A), fontSize: 30, fontWeight: FontWeight.w800)),
              Text(t, style: const TextStyle(color: Colors.white60)),
            ])),
        ]),
      ]),
    );
  }

  Future<void> kembalikan(Map l) async {
    final ya = await showDialog<bool>(
        context: context,
        builder: (x) => AlertDialog(title: Text('Kembalikan ${l['alat']}?'), content: const Text('Serahkan alatnya ke admin. Status selesai setelah admin menerima.'), actions: [
              TextButton(onPressed: () => Navigator.pop(x), child: const Text('Batal')),
              FilledButton(onPressed: () => Navigator.pop(x, true), child: const Text('Ajukan')),
            ]));
    if (ya != true) return;
    try {
      await Api.send('POST', '/kembalikan/${l['kode']}');
    } catch (e) {
      if (mounted) toast(context, e);
    }
    if (mounted) segarkan();
  }

  Future<void> keluar() async {
    try {
      await Api.send('POST', '/logout');
    } catch (_) {}
    await hapusSesi();
    segarkan();
  }

  Future<void> masuk() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginMhs()));
    segarkan();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: data,
        builder: (context, s) {
          if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (s.hasError) return TextButton(onPressed: segarkan, child: Text('${s.error}\nCoba lagi'));
          final daftar = s.data;
          if (daftar == null) {
            return Padding(
              padding: const EdgeInsets.all(32),
              child: Column(children: [
                const Icon(Icons.badge_outlined, size: 72, color: jingga),
                const SizedBox(height: 12),
                const Text('Masuk untuk meminjam alat dan memantau statusnya.', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: masuk, child: const Text('Masuk atau daftar')),
              ]),
            );
          }
          return Column(children: [
            profil(daftar),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 10),
              child: Row(children: [
                const Expanded(child: Text('Tiket pinjaman', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: gelap))),
                IconButton(tooltip: 'Perbarui status', onPressed: segarkan, icon: const Icon(Icons.refresh)),
              ]),
            ),
            if (daftar.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('Belum ada pinjaman. Pilih alat di tab Jelajah.')),
            for (final l in daftar) tiket(l),
          ]);
        },
      );
}
