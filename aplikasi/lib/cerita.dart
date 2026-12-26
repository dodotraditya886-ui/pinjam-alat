import 'package:flutter/material.dart';

const _jingga = Color(0xFFF26207);
// Data ilustrasi. Ganti dengan komentar asli kalau sudah ada.
const _data = [
  ('Mahasiswa A', 'Informatika', 'Pinjam proyektor untuk presentasi tinggal ajukan dari HP. Statusnya kelihatan, jadi tidak perlu bolak-balik bertanya.'),
  ('Mahasiswa B', 'Ilmu Komunikasi', 'Kamera untuk tugas video bisa dipesan beberapa hari sebelumnya, jadi jadwal syuting lebih tenang.'),
  ('Mahasiswa C', 'Teknik Elektro', 'Multimeter dan solder gampang dicari. Batas pengembaliannya jelas, ada hitungan sisa hari.'),
  ('Mahasiswa D', 'Desain', 'Tablet grafisnya membantu sekali. Selesai lebih cepat, langsung saya ajukan pengembalian.'),
  ('Mahasiswa E', 'Sistem Informasi', 'Tidak ada formulir kertas. Kode pinjam tersimpan di akun, tinggal ditunjukkan ke admin.'),
];

class Cerita extends StatefulWidget {
  const Cerita({super.key});
  @override
  State<Cerita> createState() => _CeritaState();
}

class _CeritaState extends State<Cerita> with SingleTickerProviderStateMixin {
  static const langkah = 364.0;
  late final gerak = AnimationController(vsync: this, duration: const Duration(seconds: 40))..repeat();

  @override
  void dispose() {
    gerak.dispose();
    super.dispose();
  }

  Widget kartu((String, String, String) c) => Container(
        width: 340,
        margin: const EdgeInsets.only(right: 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: const Color(0xF21F1B26), border: Border.all(color: _jingga.withAlpha(150)), borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.format_quote, color: _jingga, size: 40),
          const SizedBox(height: 8),
          Expanded(child: Text(c.$3, overflow: TextOverflow.fade, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.6))),
          const Divider(color: Colors.white12, height: 28),
          Row(children: [
            CircleAvatar(backgroundColor: _jingga, foregroundColor: Colors.white, child: Text(c.$1.substring(c.$1.length - 1))),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                Text(c.$2, maxLines: 1, style: const TextStyle(color: Color(0xFFFFAE70), fontSize: 12)),
              ]),
            ),
            const Text('★★★★★', style: TextStyle(color: Color(0xFFFFB800))),
          ]),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    // Deretan diulang tiga kali supaya sambungannya tidak terlihat.
    final deret = Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < 3; i++)
        for (final c in _data) kartu(c),
    ]);
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.symmetric(vertical: 44),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF100E13), Color(0xFF1B1622), Color(0xFFE8520A)], stops: [0, .65, 1]),
      ),
      child: Column(children: [
        const Text('Cerita Peminjam', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Contoh cerita untuk ilustrasi, bukan ulasan asli.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 28),
        SizedBox(
          height: 310,
          width: double.infinity,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              maxWidth: double.infinity,
              child: AnimatedBuilder(
                animation: gerak,
                child: deret,
                builder: (_, anak) => Transform.translate(offset: Offset(-gerak.value * langkah * _data.length, 0), child: anak),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}