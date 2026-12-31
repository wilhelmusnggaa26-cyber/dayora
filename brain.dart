import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'account.dart';
import 'data.dart';
import 'notif.dart';

const _bg = Color(0xFF14111F), _card = Color(0xFF262236), _lila = Color(0xFFA897FF), _mint = Color(0xFF7DF2C8);
final _r = Random();
int _n(int min, int max) => min + _r.nextInt(max - min + 1);

/// Satu soal. Semua jawaban berupa angka.
class Puzzle {
  final String kind, ask, hint;
  final String show;
  final int answer;
  List<int> choices = [], tiles = [], flash = [];
  Set<(int, int)> cells = {};
  Puzzle(this.kind, this.ask, this.show, this.answer, this.hint);
}

Puzzle makePuzzle(int level, int type) {
  final m = 10 * level;
  final a = _n(m, m * 3), b = _n(2, m);
  switch (type) {
    case 0:
      return Puzzle('HITUNG CEPAT', 'Angka berapa untuk kotak kosong?', '$a − ? = ${a - b}', b, 'Kurangkan: $a − ${a - b} = $b');
    case 1:
      final t = List.generate(5, (_) => _n(2, 6 + level * 3));
      final target = (List.of(t)..shuffle()).take(3).fold<int>(0, (x, y) => x + y);
      return Puzzle('HITUNG CEPAT', 'Pilih angka yang jumlahnya sama dengan target.', 'TARGET  $target', target, 'Coba mulai dari angka terbesar.')..tiles = t;
    case 2:
      List<int> g() => [_n(1, 9), _n(1, 9), _n(1, 9)];
      final x = g(), y = g(), z = g();
      String f(List<int> v, String mid) => '    ${v[0]}\n  △ $mid\n ${v[1]}    ${v[2]}';
      int s(List<int> v) => v[0] + v[1] + v[2];
      return Puzzle('LOGIKA ANGKA', 'Angka berapa di segitiga terakhir?', '${f(x, '${s(x)}')}\n\n${f(y, '${s(y)}')}\n\n${f(z, '?')}', s(z), 'Jumlahkan ketiga angka di sudut.');
    case 3:
      final k = _n(3, 8 + level * 2);
      final v = List.generate(4, (i) => _n(1, 8) + i * 7);
      return Puzzle('LOGIKA ANGKA', 'Aturannya sama. Berapa hasil terakhir?', '${[for (var i = 0; i < 3; i++) '${v[i]} → ${v[i] + k}'].join('\n')}\n${v[3]} → ?', v[3] + k, 'Setiap angka ditambah $k.');
    case 4:
      final d = _n(2, 4 + level * 2), e = _n(1, 5);
      return Puzzle('LOGIKA ANGKA', 'Setiap bentuk mewakili angka.', '◆ + ◆ = ${2 * d}\n▲ − ◆ = $e\n▲ + ◆ = ?', 2 * d + e, '◆ = $d dan ▲ = ${d + e}.');
    case 5:
      final w = _n(2, 4);
      final cells = <(int, int)>{for (var x = 0; x < w; x++) (x, 1)};
      for (var x = 0; x < w; x++) {
        if (_r.nextBool()) cells.add((x, 0));
        if (level > 1 && _r.nextBool()) cells.add((x, 2));
      }
      var total = 0;
      for (var k = 1; k <= 3; k++) {
        for (var x = 0; x < w; x++) {
          for (var y = 0; y < 3; y++) {
            if ([for (var i = 0; i < k; i++) for (var j = 0; j < k; j++) (x + i, y + j)].every(cells.contains)) total++;
          }
        }
      }
      return Puzzle('TAKSIR & HITUNG', 'Berapa jumlah semua persegi?', '', total, 'Hitung juga persegi besar (2×2, 3×3).')..cells = cells;
    case 6:
      final k = _n(3, 3 + level * 2);
      return Puzzle('LOGIKA ANGKA', 'Berapa lingkaran yang seimbang dengan 2 segitiga?', '▲ = ${'●' * k}\n▲▲ = ? × ●', 2 * k, '1 segitiga = $k lingkaran.')..choices = ([k, 2 * k, 3 * k]..shuffle());
    case 7:
      final x = _n(2, 4 + level * 2), y = _n(2, 9);
      return Puzzle('HITUNG CEPAT', 'Hitung, lalu masukkan hasilnya.', '$x × $y = ?', x * y, 'Jumlahkan $x sebanyak $y kali.');
    case 8:
      final x = _n(2, 4 + level * 2), y = _n(2, 9);
      return Puzzle('HITUNG CEPAT', 'Hitung pembagiannya.', '${x * y} ÷ $y = ?', x, '$x × $y = ${x * y}.');
    case 9:
      final d = _n(2, 3 + level * 3), s = _n(1, 20);
      return Puzzle('POLA', 'Angka berikutnya?', '$s, ${s + d}, ${s + 2 * d}, ${s + 3 * d}, ?', s + 4 * d, 'Selisihnya selalu $d.');
    case 10:
      final s = _n(1, 3 + level);
      return Puzzle('POLA', 'Angka berikutnya?', '$s, ${s * 2}, ${s * 4}, ${s * 8}, ?', s * 16, 'Setiap angka dikali 2.');
    case 11:
      final p = [10, 20, 25, 50][_r.nextInt(4)], base = _n(1, 5 * level) * 20;
      return Puzzle('PERSEN', 'Berapa hasilnya?', '$p% dari $base', base * p ~/ 100, '$base × $p ÷ 100.');
    case 12:
      final mid = _n(10, 10 + m), d = _n(1, 9);
      return Puzzle('RATA-RATA', 'Berapa rata-ratanya?', '${mid - d}, $mid, ${mid + d}', mid, 'Jumlahkan lalu bagi 3.');
    case 13:
      final x = _n(2, 8 + level * 3), k = _n(2, 5), c = _n(1, 20);
      return Puzzle('ALJABAR', 'Berapa nilai x?', '${k}x + $c = ${k * x + c}', x, 'Kurangi $c, lalu bagi $k.');
    case 14:
      final v = _n(2, 4 + level * 2), res = _n(2, 9);
      return Puzzle('LISTRIK', 'Hukum Ohm: berapa tegangannya (volt)?', 'I = $v A\nR = $res Ω\nV = ?', v * res, 'V = I × R.');
    case 15:
      final x = _n(3, 8 + level * 2), y = _n(2, 9);
      return Puzzle('CERITA', 'Baca, lalu hitung.', 'Sari punya $x kotak.\nTiap kotak berisi $y resistor.\nSudah dipakai $y resistor.\nSisa berapa?', x * y - y, '$x × $y − $y.');
    case 16:
      final h = _n(1, 3 + level), min = _n(1, 5) * 10;
      return Puzzle('WAKTU', 'Berapa menit totalnya?', '$h jam $min menit', h * 60 + min, '1 jam = 60 menit.');
    default:
      final f = List.generate(3 + level.clamp(1, 3), (_) => _n(2, 5 + level * 3));
      return Puzzle('HITUNG CEPAT', 'Angka muncul satu per satu. Ingat totalnya.', '', f.fold<int>(0, (x, y) => x + y), 'Angkanya: ${f.join(' + ')}')..flash = f;
  }
}

class _Draw extends CustomPainter {
  final List<List<Offset>> strokes;
  final Set<(int, int)> cells;
  _Draw(this.strokes, [this.cells = const {}]);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = Colors.white;
    final w = cells.fold<int>(0, (m, e) => max(m, e.$1 + 1));
    for (final (x, y) in cells) {
      c.drawRect(Rect.fromLTWH((s.width - w * 55) / 2 + x * 55, y * 55.0, 55, 55), p);
    }
    for (final l in strokes) {
      for (var i = 1; i < l.length; i++) {
        c.drawLine(l[i - 1], l[i], p..color = _lila);
      }
    }
  }

  @override
  bool shouldRepaint(_Draw old) => true;
}

class BrainPage extends StatefulWidget {
  const BrainPage({super.key});
  @override
  State<BrainPage> createState() => _BrainState();
}

class _BrainState extends State<BrainPage> {
  String get key => 'brain:${session.value}';
  String get today => DateTime.now().toString().substring(0, 10);
  late int level = prefs.getInt('$key:level') ?? 1;
  late int correct = prefs.getInt('$key:$today') ?? 0;
  int streak = 0, type = -1, shown = -1;
  late Puzzle q;
  String typed = '', message = '';
  Set<int> chosen = {};
  List<List<Offset>> strokes = [];
  bool scratch = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    next();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void next() {
    timer?.cancel();
    var t = _r.nextInt(18);
    if (t == type) t = (t + 1) % 18; // jenis tidak muncul dua kali berurutan
    type = t;
    q = makePuzzle(level, type);
    typed = message = '';
    chosen = {};
    strokes = [];
    shown = -1;
  }

  Future<void> check(int value) async {
    if (message.isNotEmpty) return;
    final ok = value == q.answer;
    setState(() {
      streak = ok ? streak + 1 : 0;
      if (ok) correct++;
      if (ok && streak % 5 == 0 && level < 5) level++;
      if (!ok && level > 1) level--;
      message = ok ? '✓ Benar!${streak > 1 ? '  ✦ $streak berturut-turut!' : ''}' : 'Jawabannya ${q.answer}.\n${q.hint}';
    });
    await prefs.setInt('$key:level', level);
    await prefs.setInt('$key:$today', correct);
    if (ok) {
      await Store.save(Item(kind: 'quiz', category: 'Otak', at: DateTime.now(), status: 1, priority: 1));
      Notif.changed.value++;
    }
  }

  void flash() {
    setState(() => shown = 0);
    timer = Timer.periodic(const Duration(milliseconds: 1100), (t) {
      setState(() => shown++);
      if (shown >= q.flash.length) t.cancel();
    });
  }

  Widget box(Widget child, {Color color = _card, VoidCallback? tap}) => Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
          color: color,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
              onTap: tap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(padding: const EdgeInsets.all(14), child: Center(child: child)))));

  Widget text(String s, [double size = 16, Color color = Colors.white]) => Text(s,
      textAlign: TextAlign.center, style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w700));

  Widget answerArea() {
    if (message.isNotEmpty) {
      return Column(children: [
        box(text(message, 20, message.startsWith('✓') ? _mint : Colors.orange)),
        FilledButton(onPressed: () => setState(next), child: const Text('Lanjut')),
      ]);
    }
    if (q.flash.isNotEmpty && shown < q.flash.length) {
      return shown < 0
          ? FilledButton(onPressed: flash, child: Text('Mulai (${q.flash.length} angka)'))
          : text('${q.flash[shown]}', 80, _lila);
    }
    if (q.choices.isNotEmpty) {
      return Row(children: [for (final c in q.choices) Expanded(child: box(text('$c', 24), tap: () => check(c)))]);
    }
    if (q.tiles.isNotEmpty) {
      final sum = chosen.fold<int>(0, (s, i) => s + q.tiles[i]);
      return Column(children: [
        text('Jumlah sekarang: $sum'),
        Wrap(alignment: WrapAlignment.center, children: [
          for (var i = 0; i < q.tiles.length; i++)
            SizedBox(width: 100, child: box(text('${q.tiles[i]}', 28), color: chosen.contains(i) ? const Color(0xFF5B4BB5) : _card, tap: () {
              setState(() => chosen.contains(i) ? chosen.remove(i) : chosen.add(i));
              final now = chosen.fold<int>(0, (s, i) => s + q.tiles[i]);
              if (now == q.answer) check(now);
            })),
        ]),
      ]);
    }
    return Column(children: [
      text('? = ${typed.isEmpty ? '▢' : typed}', 34, _lila),
      for (final row in const [['1', '2', '3', '4', '5', '⌫'], ['6', '7', '8', '9', '0', '✓']])
        Row(children: [
          for (final k in row)
            Expanded(child: box(text(k, 22), color: k == '✓' ? const Color(0xFF5B4BB5) : _card, tap: () {
              if (k == '✓') {
                if (typed.isNotEmpty) check(int.parse(typed));
              } else {
                setState(() {
                  if (k == '⌫') {
                    if (typed.isNotEmpty) typed = typed.substring(0, typed.length - 1);
                  } else if (typed.length < 4) {
                    typed += k;
                  }
                });
              }
            })),
        ]),
    ]);
  }

  @override
  Widget build(BuildContext context) => Theme(
      data: Theme.of(context).copyWith(textTheme: Theme.of(context).textTheme.apply(fontFamily: 'Outfit')),
      child: Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(backgroundColor: _bg, foregroundColor: Colors.white, title: const Text('Latihan Otak')),
      body: Stack(children: [
        ListView(padding: const EdgeInsets.all(14), children: [
          Row(children: [
            Expanded(child: box(text('Level\n$level'))),
            Expanded(child: box(text('Benar hari ini\n$correct'))),
            Expanded(child: box(text('Beruntun\n$streak', 16, streak > 2 ? _mint : Colors.white))),
          ]),
          Row(children: [
            Expanded(child: Text(q.kind, style: const TextStyle(color: _lila, fontWeight: FontWeight.w900, letterSpacing: 1.5))),
            TextButton(onPressed: () => setState(() { streak = 0; next(); }), child: const Text('Lewati ›')),
          ]),
          text(q.ask, 21),
          Wrap(alignment: WrapAlignment.end, children: [
            TextButton.icon(onPressed: () => setState(() => scratch = true), icon: const Icon(Icons.edit), label: const Text('Kertas coretan')),
            TextButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(q.hint))),
                icon: const Icon(Icons.lightbulb_outline), label: const Text('Petunjuk')),
          ]),
          if (q.cells.isNotEmpty) box(SizedBox(height: 170, width: double.infinity, child: CustomPaint(painter: _Draw(const [], q.cells)))),
          if (q.show.isNotEmpty) box(text(q.show, 26)),
          const SizedBox(height: 10),
          answerArea(),
        ]),
        if (scratch) ...[
          Positioned.fill(child: GestureDetector(
              onPanStart: (d) => setState(() => strokes.add([d.localPosition])),
              onPanUpdate: (d) => setState(() => strokes.last.add(d.localPosition)),
              child: Container(color: Colors.black45, child: CustomPaint(painter: _Draw(strokes))))),
          Positioned(left: 14, right: 14, bottom: 20, child: Row(children: [
            Expanded(child: box(text('↶ Urungkan'), tap: () => setState(() { if (strokes.isNotEmpty) strokes.removeLast(); }))),
            Expanded(child: box(text('🗑 Buang'), tap: () => setState(strokes.clear))),
            Expanded(child: box(text('✓ Selesai'), color: const Color(0xFF5B4BB5), tap: () => setState(() => scratch = false))),
          ])),
        ],
      ])));
}
