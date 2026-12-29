import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data.dart';
import 'main.dart';
import 'motor.dart';
import 'notif.dart';

const langs = {
  'Python': 'Variabel langsung diisi: x = 5. Blok ditandai indentasi. range(1, 4) menghasilkan 1, 2, 3. // adalah bagi bulat, % sisa bagi.',
  'Bahasa C': 'Setiap variabel punya tipe: int x = 5; Blok memakai { }. printf("%d", x) mencetak bilangan bulat. Indeks array mulai dari 0.',
  'Java': 'Tipe ditulis seperti C: int x = 5; Cetak dengan System.out.print(x). Potongan kode di sini berada di dalam method main.',
};

/// Soal dibuat dari angka acak, jadi praktis tidak berulang.
(String, int, String) make(String lang, Random r) {
  final py = lang == 'Python';
  final a = 4 + r.nextInt(40), b = 2 + r.nextInt(8), n = 3 + r.nextInt(10);
  String out(String v) => py ? 'print($v)' : lang == 'Java' ? 'System.out.print($v);' : 'printf("%d", $v);';
  String d(String s) => py ? s : 'int $s;';
  switch (r.nextInt(6)) {
    case 0:
      final head = py ? 'for i in range(1, ${n + 1}):\n    total += i' : 'for (int i = 1; i <= $n; i++) {\n  total += i;\n}';
      return ('${d('total = 0')}\n$head\n${out('total')}', n * (n + 1) ~/ 2, 'Perulangan menjumlahkan 1 sampai $n: n(n+1)/2.');
    case 1:
      final body = py
          ? 'if x > ${b * 5}:\n    y = x - $b\nelse:\n    y = x + $b'
          : 'int y;\nif (x > ${b * 5}) {\n  y = x - $b;\n} else {\n  y = x + $b;\n}';
      final yes = a > b * 5;
      return ('${d('x = $a')}\n$body\n${out('y')}', yes ? a - b : a + b, 'Syarat $a > ${b * 5} ${yes ? 'benar, jadi masuk if' : 'salah, jadi masuk else'}.');
    case 2:
      return ('${d('x = $a')}\n${out('x % $b')}', a % b, '% adalah sisa bagi $a dengan $b.');
    case 3:
      final list = List.generate(5, (_) => r.nextInt(50));
      final i = r.nextInt(5);
      final decl = py ? 'a = $list' : lang == 'Java' ? 'int[] a = {${list.join(', ')}};' : 'int a[] = {${list.join(', ')}};';
      return ('$decl\n${out('a[$i]')}', list[i], 'Indeks mulai dari 0, jadi a[$i] adalah elemen ke-${i + 1}.');
    case 4:
      var x = a * 3, c = 0;
      while (x > 1) {
        x ~/= 2;
        c++;
      }
      final loop = py
          ? 'while x > 1:\n    x = x // 2\n    c += 1'
          : 'while (x > 1) {\n  x = x / 2;\n  c++;\n}';
      return ('${d('x = ${a * 3}')}\n${d('c = 0')}\n$loop\n${out('c')}', c, 'x terus dibagi dua (bulat) sampai 1. c menghitung berapa kali: $c.');
    default:
      final fn = py ? 'def f(x):\n    return x * $b + $n' : '${lang == 'Java' ? 'static ' : ''}int f(int x) {\n  return x * $b + $n;\n}';
      return ('$fn\n\n${out('f($a)')}', a * b + n, 'x diganti $a: $a × $b + $n.');
  }
}

class CodeLab extends StatelessWidget {
  const CodeLab({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Belajar Coding')),
      body: ListView(children: [
        for (final l in langs.keys)
          panel(ListTile(
              leading: const Icon(Icons.code, color: ungu, size: 34),
              title: Text(l, style: const TextStyle(fontWeight: FontWeight.w900)),
              subtitle: Text(langs[l]!),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CodeQuiz(l))))),
      ]));
}

class CodeQuiz extends StatefulWidget {
  final String lang;
  const CodeQuiz(this.lang, {super.key});
  @override
  State<CodeQuiz> createState() => _CodeQuizState();
}

class _CodeQuizState extends State<CodeQuiz> {
  final r = Random();
  final seen = <String>{};
  late (String, int, String) q;
  late List<int> options;
  int count = 0, score = 0;
  int? picked;

  @override
  void initState() {
    super.initState();
    next();
  }

  void next() {
    do {
      q = make(widget.lang, r);
    } while (!seen.add(q.$1));
    final set = {q.$2};
    while (set.length < 4) {
      set.add(q.$2 + r.nextInt(11) - 5);
    }
    options = set.toList()..shuffle();
    picked = null;
    count++;
  }

  Future<void> pick(int o) async {
    if (picked != null) return;
    setState(() => picked = o);
    if (o == q.$2) {
      score++;
      await Store.save(Item(kind: 'quiz', category: 'Coding', at: DateTime.now(), status: 1, priority: 1));
      Notif.changed.value++;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text('${widget.lang}  •  $score/$count')),
      body: ListView(padding: const EdgeInsets.all(8), children: [
        head('Apa output program ini?'),
        panel(Padding(
            padding: const EdgeInsets.all(18),
            child: Text(q.$1, style: const TextStyle(fontFamily: 'monospace', color: Colors.white, fontSize: 15))),
            color: const Color(0xFF111827)),
        for (final o in options)
          panel(ListTile(title: Text('$o', textAlign: TextAlign.center), onTap: () => pick(o)),
              color: picked == null ? Colors.white : o == q.$2 ? mint : o == picked ? const Color(0xFFFFE0E0) : Colors.white),
        if (picked != null) ...[
          panel(Padding(padding: const EdgeInsets.all(16), child: Text('${picked == q.$2 ? '✅ Benar!' : '❌ Jawaban: ${q.$2}'}\n💡 ${q.$3}')), color: lilac),
          Padding(padding: const EdgeInsets.all(16), child: FilledButton(onPressed: () => setState(next), child: const Text('Soal berikutnya'))),
        ],
      ]));
}

class CircuitLab extends StatelessWidget {
  const CircuitLab({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Lab Rangkaian')),
      body: ListView(children: [
        panel(ListTile(
            leading: const Icon(Icons.electric_bolt, color: ungu, size: 34),
            title: const Text('Simulator Motor 3 Fasa', style: TextStyle(fontWeight: FontWeight.w900)),
            subtitle: const Text('DOL dan star-delta, di dalam aplikasi'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MotorLab())))),
        for (final (name, info, url) in const [
          ('Wokwi', 'Rangkai dan coding Arduino Uno, Mega, ESP32, servo, stepper, sensor', 'https://wokwi.com'),
          ('Tinkercad Circuits', 'Rangkai komponen dengan tampilan visual', 'https://www.tinkercad.com/circuits'),
        ])
          panel(ListTile(
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
              subtitle: Text(info),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication))),
      ]));
}
