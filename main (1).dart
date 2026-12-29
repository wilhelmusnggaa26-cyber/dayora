import 'dart:math';
import 'package:flutter/material.dart';
import 'data.dart';
import 'extra.dart';
import 'form.dart';
import 'learn.dart';
import 'notif.dart';
import 'pages.dart';

const navy = Color(0xFF0F2167), ungu = Color(0xFF2A3EB1), teal = Color(0xFF1FA87A);
const gold = Color(0xFFE8C07D);
const orange = Color(0xFFFF8A50), lilac = Color(0xFFEFEDFD), mint = Color(0xFFE2F5F2);
const grad = LinearGradient(
    colors: [Color(0xFF070F33), navy, Color(0xFF5B3FC4)],
    begin: Alignment.topLeft, end: Alignment.bottomRight);

String fmt(DateTime d) {
  String p(int n) => n.toString().padLeft(2, '0');
  return '${p(d.day)}/${p(d.month)}/${d.year} ${p(d.hour)}:${p(d.minute)}';
}

Widget panel(Widget child, {Color color = Colors.white}) => Container(
    margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18), boxShadow: const [
      BoxShadow(color: Color(0x145B45D6), blurRadius: 12, offset: Offset(0, 4))
    ]),
    child: Material(type: MaterialType.transparency, child: child));

Widget head(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
    child: Text(t, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: navy)));

Widget ring(double v, {double size = 92, Color color = teal}) => SizedBox(
    width: size,
    height: size,
    child: Stack(fit: StackFit.expand, alignment: Alignment.center, children: [
      CircularProgressIndicator(
          value: v, strokeWidth: size / 10, color: color, backgroundColor: lilac),
      Center(child: Text('${(v * 100).round()}%',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: size / 5, color: navy))),
    ]));

class Swoosh extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    Path wave(double y) => Path()
      ..moveTo(0, s.height)
      ..cubicTo(s.width * .4, s.height * .75, s.width * .7, s.height * y, s.width, s.height * (y - .25))
      ..lineTo(s.width, s.height)
      ..close();
    // volumetric light: berkas cahaya lembut
    final ray = Paint()
      ..color = const Color(0x22FFFFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    for (var k = 0; k < 3; k++) {
      final x = s.width * (.55 + k * .17);
      c.drawPath(Path()
        ..moveTo(x, 0)
        ..lineTo(x + 24, 0)
        ..lineTo(x - s.width * .28, s.height)
        ..lineTo(x - s.width * .4, s.height)
        ..close(), ray);
    }
    // instancing prosedural + bloom: titik cahaya berulang dari satu pola
    final rnd = Random(7);
    for (var k = 0; k < 28; k++) {
      final p = Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height * .75);
      final r = 1 + rnd.nextDouble() * 2.5;
      c.drawCircle(p, r * 3, Paint()
        ..color = const Color(0x66FFD58A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      c.drawCircle(p, r * .7, Paint()..color = Colors.white);
    }
    // kilau emas dan pantulannya
    c.drawPath(wave(.78), Paint()
      ..color = gold
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    c.drawPath(wave(.8), Paint()..color = gold);
    c.drawPath(wave(.9), Paint()..color = const Color(0x55FFFFFF));
  }

  @override
  bool shouldRepaint(Swoosh old) => false;
}

Widget header(BuildContext c, String title, [String? sub, String emoji = '']) => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
    child: DecoratedBox(
        decoration: const BoxDecoration(gradient: grad),
        child: CustomPaint(
            painter: Swoosh(),
            child: Padding(
                padding: EdgeInsets.fromLTRB(24, MediaQuery.of(c).padding.top + 28, 24, 44),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                    if (sub != null) Text(sub, style: const TextStyle(color: Colors.white70)),
                  ])),
                  Text(emoji, style: const TextStyle(fontSize: 60)),
                ])))));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Notif.init();
  runApp(MaterialApp(
    title: 'Whilora',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: ungu, primary: ungu),
        scaffoldBackgroundColor: const Color(0xFFF6F5FE),
        appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white)),
    home: const Shell(),
  ));
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  List<Item> items = [];

  @override
  void initState() {
    super.initState();
    Notif.changed.addListener(load);
    load();
  }

  Future<void> load() async {
    final r = await Store.all();
    if (mounted) setState(() => items = r);
  }

  Future<void> edit(Item i) async {
    final saved = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => ItemForm(i)));
    if (saved == true) setState(() => tab = 0);
    load();
  }

  void add(String kind, [DateTime? at]) => edit(Item(
      kind: kind,
      category: categories[kind]!.first,
      at: at ?? DateTime.now().add(const Duration(hours: 2))));

  Widget tile(Item i) => panel(ListTile(
        leading: i.isTask
            ? Checkbox(
                shape: const CircleBorder(),
                value: i.done,
                onChanged: (v) async {
                  i.status = v! ? 2 : 0;
                  await Store.save(i);
                  await Notif.schedule(i);
                  load();
                })
            : Container(width: 6, height: 40, color: ungu),
        title: Text(i.title, style: const TextStyle(fontWeight: FontWeight.w800, color: navy)),
        subtitle: Text(
            i.isTask
                ? 'Prioritas ${['Rendah', 'Sedang', 'Tinggi'][i.priority]}\nDeadline: ${fmt(i.at)}'
                : '${fmt(i.at)}\n${i.location.isEmpty ? i.category : i.location}',
            style: TextStyle(color: i.late ? Colors.red : Colors.black54)),
        onTap: () => edit(i),
      ));

  Widget stat(int n, String label, Color color) => Expanded(
      child: panel(Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: color, width: 4))),
          child: Column(children: [
            Text('$n', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: navy)),
            Text(label, style: const TextStyle(fontSize: 12, color: navy)),
          ]))));

  Widget home() {
    final now = DateTime.now();
    final tasks = items.where((i) => i.isTask).toList();
    final events = items.where((i) => i.kind == 'jadwal').toList();
    final active = tasks.where((i) => !i.done).toList();
    final next = events.where((i) => i.at.isAfter(now)).take(2);
    return ListView(padding: const EdgeInsets.only(bottom: 20), children: [
      header(context, 'Halo, Whily! 👋', 'Terus semangat hari ini!', '🧑‍🎓'),
      panel(ListTile(
          title: Text(fmt(now), style: const TextStyle(fontWeight: FontWeight.w700)),
          trailing: const Icon(Icons.calendar_month, color: ungu))),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Row(children: [
            stat(events.where((i) => DateUtils.isSameDay(i.at, now)).length, 'Agenda', ungu),
            stat(active.length, 'Tugas Aktif', orange),
            stat(active.where((i) => !i.late && i.at.difference(now).inDays < 3).length, 'Deadline', teal),
          ])),
      head('Kegiatan Berikutnya'),
      if (next.isEmpty)
        panel(ListTile(
            leading: const Icon(Icons.add_circle, color: ungu),
            title: const Text('Tambah kegiatan'),
            onTap: () => add('jadwal'))),
      ...next.map(tile),
      head('Jelajahi'),
      explore(context),
      head('Progress Tugas'),
      panel(Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            ring(tasks.isEmpty ? 0 : (tasks.length - active.length) / tasks.length),
            const SizedBox(width: 20),
            Expanded(child: Text('${tasks.length - active.length} dari ${tasks.length} tugas selesai')),
          ]))),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: [
          home(),
          SchedulePage(items, tile, (d) => add('jadwal', d)),
          TaskPage(items, tile, () => add('tugas')),
          LearnPage(items),
          ProfilePage(items),
        ][tab],
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: lilac,
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Jadwal'),
            NavigationDestination(icon: Icon(Icons.check_box), label: 'Tugas'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Belajar'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      );
}
