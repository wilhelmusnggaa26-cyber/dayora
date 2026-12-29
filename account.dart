import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';

/// Akun lokal: tersimpan hanya di HP ini.
final session = ValueNotifier<String?>(null);
final themeDark = ValueNotifier<bool>(false);
Map<String, dynamic> user = {};
late SharedPreferences prefs;

String get userName => (user['name'] ?? 'Pengguna') as String;
String hashPw(String email, String pw) => sha256.convert(utf8.encode('$email:$pw')).toString();

Future<void> loadAccount() async {
  prefs = await SharedPreferences.getInstance();
  themeDark.value = dark = prefs.getBool('dark') ?? false;
  final email = prefs.getString('session');
  final raw = email == null ? null : prefs.getString('u:$email');
  if (raw != null) {
    user = jsonDecode(raw);
    session.value = email;
  }
}

Future<void> saveUser(String email) => prefs.setString('u:$email', jsonEncode(user));

Future<void> logout() async {
  await prefs.remove('session');
  session.value = null;
}

Widget input(TextEditingController c, String label, {bool secret = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
        controller: c,
        obscureText: secret,
        decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))));

void notify(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginState();
}

class _LoginState extends State<LoginPage> {
  final name = TextEditingController(), email = TextEditingController(), pw = TextEditingController();
  bool register = false;

  Future<void> submit() async {
    final e = email.text.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) return notify(context, 'Email tidak valid.');
    if (pw.text.length < 6) return notify(context, 'Password minimal 6 karakter.');
    final raw = prefs.getString('u:$e');
    if (register) {
      if (raw != null) return notify(context, 'Email sudah terdaftar.');
      if (name.text.trim().isEmpty) return notify(context, 'Nama wajib diisi.');
      user = {'name': name.text.trim(), 'hash': hashPw(e, pw.text)};
      await saveUser(e);
    } else {
      if (raw == null || jsonDecode(raw)['hash'] != hashPw(e, pw.text)) {
        return notify(context, 'Email atau password salah.');
      }
      user = jsonDecode(raw);
    }
    await prefs.setString('session', e);
    session.value = e;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
          body: ListView(padding: EdgeInsets.zero, children: [
        header(context, 'Whilora', 'Organize Your Life, Empower Your Future.', '🎓'),
        Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(register ? 'Buat akun' : 'Masuk', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 18),
              if (register) input(name, 'Nama lengkap'),
              input(email, 'Email'),
              input(pw, 'Password', secret: true),
              FilledButton(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                  onPressed: submit,
                  child: Text(register ? 'Daftar' : 'Masuk')),
              TextButton(
                  onPressed: () => setState(() => register = !register),
                  child: Text(register ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar')),
              const Text('Akun tersimpan di HP ini saja.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
            ])),
      ]));
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsPage> {
  late final fields = {
    for (final k in ['name', 'major', 'campus', 'year'])
      k: TextEditingController(text: (user[k] ?? '') as String)
  };
  final oldPw = TextEditingController(), newPw = TextEditingController();

  Future<void> saveData() async {
    if (fields['name']!.text.trim().isEmpty) return notify(context, 'Nama wajib diisi.');
    fields.forEach((k, c) => user[k] = c.text.trim());
    await saveUser(session.value!);
    if (mounted) notify(context, 'Data diri tersimpan.');
  }

  Future<void> changePw() async {
    final e = session.value!;
    if (user['hash'] != hashPw(e, oldPw.text)) return notify(context, 'Password lama salah.');
    if (newPw.text.length < 6) return notify(context, 'Password baru minimal 6 karakter.');
    user['hash'] = hashPw(e, newPw.text);
    await saveUser(e);
    oldPw.clear();
    newPw.clear();
    if (mounted) notify(context, 'Password diganti.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SwitchListTile(
            title: const Text('Tema gelap'),
            secondary: const Icon(Icons.dark_mode),
            value: themeDark.value,
            onChanged: (v) {
              dark = v;
              themeDark.value = v;
              prefs.setBool('dark', v);
              setState(() {});
            }),
        ExpansionTile(leading: const Icon(Icons.badge), title: const Text('Data diri'), children: [
          const SizedBox(height: 8),
          input(fields['name']!, 'Nama lengkap'),
          input(fields['major']!, 'Program studi'),
          input(fields['campus']!, 'Universitas'),
          input(fields['year']!, 'Angkatan'),
          FilledButton(onPressed: saveData, child: const Text('Simpan')),
        ]),
        ExpansionTile(leading: const Icon(Icons.person), title: const Text('Akun'), subtitle: Text(session.value ?? ''), children: [
          const SizedBox(height: 8),
          input(oldPw, 'Password lama', secret: true),
          input(newPw, 'Password baru', secret: true),
          FilledButton(onPressed: changePw, child: const Text('Ganti password')),
          TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await logout();
              },
              child: const Text('Keluar', style: TextStyle(color: Colors.red))),
        ]),
      ]));
}
