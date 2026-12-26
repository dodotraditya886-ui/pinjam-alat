import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'home.dart';
import 'katalog.dart';

const pine = Color(0xFF9A3B00),
    paper = Color(0xFFF5F4F2),
    gold = Color(0xFFFFD66B);
void toast(BuildContext c, Object e) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('$e')));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  Api.server = prefs.getString('server') ?? Api.server;
  runApp(
    MaterialApp(
      title: 'Pinjam Alat',
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: pine, surface: paper),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const Katalog(),
    ),
  );
}

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final server = TextEditingController(text: Api.server),
      email = TextEditingController(),
      pass = TextEditingController();

  Future<void> masuk() async {
    Api.server = server.text.trim().replaceAll(RegExp(r'/+$'), '');
    try {
      Api.token = (await Api.send('POST', '/login', {
        'email': email.text.trim(),
        'password': pass.text,
      }))['token'];
      (await SharedPreferences.getInstance()).setString('server', Api.server);
      if (mounted)
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const Home()),
          (_) => false,
        );
    } catch (e) {
      if (mounted) toast(context, e);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: paper),
    body: ListView(
      padding: const EdgeInsets.all(28),
      children: [
        const SizedBox(height: 48),
        const Icon(Icons.handyman, size: 72, color: pine),
        const Text(
          'Pinjam Alat',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
        ),
        for (final (c, label) in [
          (email, 'Email'),
          (pass, 'Password'),
          (server, 'Alamat server'),
        ])
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: TextField(
              controller: c,
              obscureText: c == pass,
              decoration: InputDecoration(labelText: label),
            ),
          ),
        const SizedBox(height: 20),
        FilledButton(onPressed: masuk, child: const Text('Masuk')),
      ],
    ),
  );
}
