import 'package:flutter/material.dart';
import 'api.dart';
import 'main.dart';

class BookForm extends StatefulWidget {
  const BookForm(this.book, {super.key});
  final Map? book;
  @override
  State<BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<BookForm> {
  static const keys = ['judul', 'penulis', 'tahun', 'kategori', 'sinopsis'];
  final form = GlobalKey<FormState>();
  late final c = {for (final k in keys) k: TextEditingController(text: '${widget.book?[k] ?? ''}')};
  late bool dipinjam = widget.book?['dipinjam'] == true;

  Future<void> kirim(String method) async {
    try {
      final id = widget.book?['id'];
      await Api.send(method, id == null ? '/books' : '/books/$id',
          method == 'DELETE' ? null : {for (final k in keys) k: c[k]!.text.trim(), 'dipinjam': dipinjam});
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) toast(context, e);
    }
  }

  Future<void> hapus() async {
    final ya = await showDialog<bool>(
        context: context,
        builder: (x) => AlertDialog(title: const Text('Hapus alat ini?'), actions: [
              TextButton(onPressed: () => Navigator.pop(x), child: const Text('Batal')),
              FilledButton(onPressed: () => Navigator.pop(x, true), child: const Text('Hapus')),
            ]));
    if (ya == true) await kirim('DELETE');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.book == null ? 'Alat baru' : 'Ubah alat'), actions: [
          if (widget.book != null) IconButton(icon: const Icon(Icons.delete), onPressed: hapus),
        ]),
        body: Form(
          key: form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              for (final k in keys)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: TextFormField(
                    controller: c[k],
                    maxLines: k == 'sinopsis' ? 4 : 1,
                    keyboardType: k == 'tahun' ? TextInputType.number : null,
                    decoration: InputDecoration(labelText: const {'judul': 'Nama alat', 'penulis': 'Merek', 'tahun': 'Tahun beli', 'kategori': 'Kategori', 'sinopsis': 'Keterangan'}[k]),
                    validator: (v) => k != 'sinopsis' && (v ?? '').trim().isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
              SwitchListTile(title: const Text('Sedang dipinjam'), value: dipinjam, onChanged: (v) => setState(() => dipinjam = v)),
              FilledButton(onPressed: () {
                if (form.currentState!.validate()) kirim(widget.book == null ? 'POST' : 'PUT');
              }, child: const Text('Simpan')),
            ]),
          ),
        ),
      );
}