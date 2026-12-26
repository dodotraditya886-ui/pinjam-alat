import 'package:flutter/material.dart';

const _gelap = Color(0xFF14111F), _jingga = Color(0xFFC2450C);

class CaraKerja extends StatelessWidget {
  const CaraKerja({super.key});

  Widget kotak(String teks, {IconData? ikon, Color warna = const Color(0xFFFFF3EC), Color huruf = _gelap}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(8), border: Border.all(color: huruf.withAlpha(60))),
        child: Row(children: [
          if (ikon != null) ...[Icon(ikon, size: 18, color: huruf), const SizedBox(width: 8)],
          Expanded(child: Text(teks, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: huruf, fontWeight: FontWeight.w700, fontSize: 12))),
        ]),
      );

  Widget kartu(int n, IconData ikon, String judul, String isi, List<Color> latar, Color huruf, List<Widget> contoh) => Container(
        width: 270,
        height: 390,
        margin: const EdgeInsets.only(right: 14),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: latar)),
        child: Stack(children: [
          Positioned(right: -6, top: -28, child: Text('0$n', style: TextStyle(fontSize: 128, fontWeight: FontWeight.w900, color: Colors.white.withAlpha(n == 1 ? 200 : 32)))),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(ikon, size: 16, color: n == 2 ? Colors.white : const Color(0xFFE8590C)),
                const SizedBox(width: 6),
                Text('LANGKAH $n', style: TextStyle(color: n == 2 ? Colors.white : const Color(0xFFE8590C), fontSize: 12, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 14),
              Text(judul, style: TextStyle(color: huruf, fontSize: 21, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(isi, style: TextStyle(color: huruf.withAlpha(200), height: 1.4)),
            ]),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: -8,
            child: Transform.rotate(
              angle: n == 2 ? .05 : -.04,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 8))]),
                child: Column(spacing: 8, children: contoh),
              ),
            ),
          ),
        ]),
      );

  Widget get panah => const Padding(padding: EdgeInsets.only(right: 14), child: CircleAvatar(radius: 16, backgroundColor: Colors.white, foregroundColor: _jingga, child: Icon(Icons.arrow_forward, size: 18)));

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 24),
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(color: const Color(0xFFFFF0E6), borderRadius: BorderRadius.circular(28)),
        child: Column(children: [
          const Text('CARA KERJA', style: TextStyle(color: _jingga, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Pinjam Alat dalam 3 Langkah', textAlign: TextAlign.center, style: TextStyle(color: _gelap, fontSize: 24, fontWeight: FontWeight.w800)),
          const Text('Tanpa antre, tanpa formulir kertas.', style: TextStyle(color: Color(0xFF4A4466))),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              kartu(1, Icons.inventory_2_outlined, 'Pilih alat', 'Masuk sebagai mahasiswa, lalu pilih alat yang tersedia.', const [Color(0xFFFFD3B0), Color(0xFFFFE3CF)], _gelap, [
                kotak('Kamera DSLR 200D', ikon: Icons.photo_camera_outlined),
                kotak('Tersedia', ikon: Icons.check_circle_outline, huruf: _jingga),
              ]),
              panah,
              kartu(2, Icons.event_outlined, 'Atur jadwal', 'Tentukan tanggal ambil dan kembali, maksimal 7 hari.', const [Color(0xFFF97316), Color(0xFFC2410C)], Colors.white, [
                kotak('Ambil hari ini', ikon: Icons.event),
                kotak('Kembali 3 hari lagi', ikon: Icons.event_available, warna: const Color(0xFFDCFCE7), huruf: const Color(0xFF15803D)),
              ]),
              panah,
              kartu(3, Icons.send_outlined, 'Ambil alatnya', 'Tunggu persetujuan admin, lalu ambil dengan membawa KTM.', const [Color(0xFF14111F), Color(0xFF3A2016)], Colors.white, [
                kotak('Pengajuan disetujui', ikon: Icons.notifications_active_outlined, warna: const Color(0xFFDCF8C6)),
                kotak('Bawa KTM saat mengambil', ikon: Icons.badge_outlined),
              ]),
            ]),
          ),
        ]),
      );
}