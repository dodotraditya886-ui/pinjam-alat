import 'package:flutter/material.dart';
import 'sampul.dart';

const _latar = Color(0xFF16121D), _jingga = Color(0xFFF26207), _muda = Color(0xFFFFAE70);

class Hero3 extends StatelessWidget {
  const Hero3({super.key, required this.alat, required this.keCara, required this.keAlat});
  final List<Map> alat;
  final VoidCallback keCara, keAlat;

  Widget tautan(String t, VoidCallback f, [Color c = Colors.white70]) => TextButton(onPressed: f, child: Text(t, style: TextStyle(color: c, fontWeight: FontWeight.w600)));

  Widget tombol(String t, VoidCallback f) => FilledButton.icon(
      onPressed: f,
      style: FilledButton.styleFrom(backgroundColor: _jingga, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18)),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.arrow_forward, size: 18),
      label: Text(t, style: const TextStyle(fontWeight: FontWeight.w800)));

  Widget notif(IconData ikon, String atas, String bawah, String kanan) => Container(
        width: 300,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xF2221D2E), border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 20, offset: Offset(0, 8))]),
        child: Row(children: [
          CircleAvatar(backgroundColor: _jingga, foregroundColor: Colors.white, child: Icon(ikon)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(atas, style: const TextStyle(color: Colors.white60, fontSize: 12)),
              Text(bawah, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ]),
          ),
          Text(kanan, style: const TextStyle(color: Color(0xFF4ADE80), fontWeight: FontWeight.w800, fontSize: 12)),
        ]),
      );

  Widget gambar() => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 460,
          height: 380,
          child: Stack(children: [
            for (var i = 0; i < alat.length && i < 3; i++)
              Positioned(left: [10.0, 250.0, 120.0][i], top: [50.0, 20.0, 30.0][i], child: Transform.rotate(angle: [-.14, .12, 0.0][i], child: Sampul(alat[i], lebar: i == 2 ? 210 : 170))),
            if (alat.isNotEmpty) Positioned(left: 0, bottom: 55, child: notif(Icons.notifications_active, 'Contoh: pengajuan disetujui', '${alat.first['judul']}', 'Siap')),
            if (alat.length > 1) Positioned(right: 0, bottom: 0, child: notif(Icons.assignment_turned_in, 'Contoh: sudah dikembalikan', '${alat[1]['judul']}', '✓ Selesai')),
          ]),
        ),
      );

  Widget teks(bool lebar) {
    final besar = TextStyle(color: Colors.white, fontSize: lebar ? 46 : 34, fontWeight: FontWeight.w900, height: 1.15);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Chip(backgroundColor: Color(0xFF26212F), avatar: Icon(Icons.circle, size: 12, color: Color(0xFF4ADE80)), label: Text('Alat kampus siap dipinjam', style: TextStyle(color: Colors.white))),
      const SizedBox(height: 18),
      Text('Alat Siap Dipakai', style: besar),
      const SizedBox(height: 6),
      Transform.rotate(
        angle: -.025,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), gradient: const LinearGradient(colors: [Color(0xFFFFD166), Color(0xFFFF8A3D)])),
          child: Text('Saat Kamu Butuh', style: besar.copyWith(color: _latar)),
        ),
      ),
      const SizedBox(height: 22),
      const Text('Ajukan dari HP, tunggu persetujuan admin, lalu ambil alatnya. Status pinjaman bisa dipantau kapan saja.', style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5)),
      const SizedBox(height: 26),
      Wrap(spacing: 14, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [tombol('Pinjam Sekarang', keAlat), tautan('Cara Kerjanya ›', keCara, _muda)]),
      const SizedBox(height: 24),
      Wrap(spacing: 22, runSpacing: 8, children: [
        for (final (i, t) in [(Icons.description_outlined, 'Tanpa kertas'), (Icons.timer_outlined, 'Ajukan 24 jam'), (Icons.visibility_outlined, 'Status transparan')])
          Row(mainAxisSize: MainAxisSize.min, children: [Icon(i, size: 18, color: _muda), const SizedBox(width: 6), Text(t, style: const TextStyle(color: Colors.white70))]),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final lebar = c.maxWidth >= 820;
        return Container(
          decoration: const BoxDecoration(color: _latar, borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
          padding: EdgeInsets.fromLTRB(lebar ? 40 : 16, 14, lebar ? 40 : 16, 36),
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1280), child: Column(children: [
            if (lebar)
              Row(children: [Expanded(child: teks(true)), const SizedBox(width: 24), Expanded(child: gambar())])
            else ...[teks(false), const SizedBox(height: 28), gambar()],
          ]))),
        );
      });
}

/// Menu atas satu baris: logo (ke beranda), tautan, pencarian, admin.
class NavAtas extends StatelessWidget {
  const NavAtas({super.key, required this.halaman, required this.pindah, required this.cari, required this.ubahCari, required this.keCara, required this.keAlat, required this.admin});
  final int halaman;
  final ValueChanged<int> pindah;
  final String cari;
  final ValueChanged<String> ubahCari;
  final VoidCallback keCara, keAlat, admin;

  @override
  Widget build(BuildContext context) {
    final ukuran = MediaQuery.sizeOf(context).width;
    final lebar = ukuran >= 900;
    Widget tautan(String t, VoidCallback f, [bool aktif = false]) => TextButton(
        onPressed: f,
        style: TextButton.styleFrom(backgroundColor: aktif ? _jingga : Colors.transparent, foregroundColor: Colors.white),
        child: Text(t));
    final logo = InkWell(
      onTap: () => pindah(0),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.handyman, color: _jingga),
        if (ukuran >= 700) const Padding(padding: EdgeInsets.only(left: 8), child: Text('PinjamAlat', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900))),
      ]),
    );
    final menu = Row(mainAxisSize: MainAxisSize.min, children: [
      tautan('Cara Kerja', keCara),
      tautan('Daftar Alat', keAlat),
      tautan('Daftar saya', () => pindah(1), halaman == 1),
      tautan('Akun', () => pindah(2), halaman == 2),
    ]);
    final kotakCari = SizedBox(
      height: 44,
      child: TextFormField(
        initialValue: cari,
        onChanged: ubahCari,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white10,
          contentPadding: EdgeInsets.zero,
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          hintText: 'Cari nama atau merek alat',
          hintStyle: const TextStyle(color: Colors.white54),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        ),
      ),
    );
    final kunciAdmin = IconButton(tooltip: 'Admin', onPressed: admin, color: Colors.white54, icon: const Icon(Icons.lock_outline, size: 18));
    return Material(
      color: _latar,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: lebar
              ? Row(children: [logo, const SizedBox(width: 16), menu, const SizedBox(width: 16), Expanded(child: kotakCari), kunciAdmin])
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Row(children: [logo, Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: menu)), kunciAdmin]),
                  const SizedBox(height: 10),
                  kotakCari,
                ]),
        ),
      ),
    );
  }
}