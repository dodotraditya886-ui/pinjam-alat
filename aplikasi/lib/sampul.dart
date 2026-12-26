import 'package:flutter/material.dart';
import 'api.dart';

const ink = Color(0xFF1B1B1D), lilac = Color(0xFFF7F5F2), indigo = Color(0xFFC9A36B);
const _ikon = {'Kamera': Icons.photo_camera_outlined, 'Proyektor': Icons.videocam_outlined, 'Audio': Icons.mic_none, 'Komputer': Icons.laptop, 'Perkakas': Icons.handyman_outlined};

/// Kartu foto alat. Kalau foto belum ada, tampil ikon kategori.
class Sampul extends StatelessWidget {
  const Sampul(this.b, {super.key, this.lebar = 100});
  final Map b;
  final double lebar;
  @override
  Widget build(BuildContext context) {
    final kecil = lebar < 60;
    return Container(
      width: lebar,
      height: lebar * 1.3,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: const Color(0xFFE9E5DE), borderRadius: BorderRadius.circular(kecil ? 6 : 14)),
      child: Stack(fit: StackFit.expand, children: [
        Image.network('${Api.server}/api/foto/${b['id']}', fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(_ikon[b['kategori']] ?? Icons.inventory_2_outlined, size: lebar * .4, color: const Color(0xFF8A7F70))),
        if (lebar >= 130)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 28, 12, 10),
              decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xDD000000)])),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${b['judul']}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, height: 1.2)),
                Text(b['dipinjam'] == true ? 'Sedang dipinjam' : '${b['penulis']}', maxLines: 1, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
          ),
      ]),
    );
  }
}