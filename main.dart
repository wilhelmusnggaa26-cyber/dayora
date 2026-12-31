import 'dart:math';
import 'package:flutter/material.dart';
import 'account.dart';
import 'brain.dart';
import 'data.dart';
import 'extra.dart';
import 'form.dart';
import 'learn.dart';
import 'notif.dart';
import 'pages.dart';
import 'semester.dart';

const navy = Color(0xFF062A78), ungu = Color(0xFF0B55D9), teal = Color(0xFF12A86B);
bool dark = false;
Color get ink => dark ? const Color(0xFFE6E8FF) : navy;
Color shade(Color c) => !dark
    ? c
    : c == Colors.white
        ? const Color(0xFF1C2240)
        : c == const Color(0xFFF6F5FE)
            ? const Color(0xFF0E1228)
            : c == lilac
                ? const Color(0xFF2B3158)
                : c == mint
                    ? const Color(0xFF1D4A3E)
                    : c == const Color(0xFFFFE0E0)
                        ? const Color(0xFF5A2A30)
                        : c;
const gold = Color(0xFFE8C07D);
const orange = Color(0xFFFF8A50), lilac = Color(0xFFEFEDFD), mint = Color(0xFFE2F5F2);
const grad = LinearGradient(
    colors: [Color(0xFF041C55), navy, Color(0xFF0B55D9)],
    begin: Alignment.topLeft, end: Alignment.bottomRight);

String fmt(DateTime d) {
  String p(int n) => n.toString().padLeft(2, '0');
  return '${p(d.day)}/${p(d.month)}/${d.year} ${p(d.hour)}:${p(d.minute)}';
}

Widget panel(Widget child, {Color color = Colors.white}) => Container(
    margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
    decoration: BoxDecoration(color: shade(color), borderRadius: BorderRadius.circular(18), boxShadow: const [
      BoxShadow(color: Color(0x145B45D6), blurRadius: 12, offset: Offset(0, 4))
    ]),
    child: Material(type: MaterialType.transparency, child: child));

Widget head(String t, [String? action, VoidCallback? onTap]) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
    child: Row(children: [
      Container(width: 5, height: 24, decoration: BoxDecoration(color: ungu, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 10),
      Expanded(child: Text(t, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink))),
      if (action != null) TextButton(onPressed: onTap, child: Text('$action →')),
    ]));

Widget ring(double v, {double size = 92, Color color = teal}) => SizedBox(
    width: size,
    height: size,
    child: Stack(fit: StackFit.expand, alignment: Alignment.center, children: [
      CircularProgressIndicator(
          value: v, strokeWidth: size / 10, color: color, backgroundColor: lilac),
      Center(child: Text('${(v * 100).round()}%',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: size / 5, color: ink))),
    ]));

class Swoosh extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    Path wave(double y) => Path()
      ..moveTo(0, s.height * y)
      ..cubicTo(s.width * .25, s.height * (y + .14), s.width * .65, s.height * (y - .06), s.width, s.height * (y - .26))
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(wave(.80), Paint()..color = const Color(0xFF2F7BFF));
    c.drawPath(wave(.86), Paint()..color = const Color(0xFFFFB81C));
    c.drawPath(wave(.92), Paint()..color = const Color(0xFFFFE3A3));
    c.drawPath(wave(.98), Paint()..color = shade(const Color(0xFFF6F5FE)));
  }

  @override
  bool shouldRepaint(Swoosh old) => true;
}

Widget header(BuildContext c, String title, [String? sub, String emoji = '']) => ClipRRect(
    borderRadius: BorderRadius.zero,
    child: DecoratedBox(
        decoration: const BoxDecoration(gradient: grad),
        child: CustomPaint(
            painter: Swoosh(),
            child: Padding(
                padding: EdgeInsets.fromLTRB(24, MediaQuery.of(c).padding.top + 28, 24, 62),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                    if (sub != null) Text(sub, style: const TextStyle(color: Colors.white70)),
                  ])),
                  Text(emoji, style: const TextStyle(fontSize: 60)),
                ])))));

Widget homeHeader(BuildContext c, String name, String date, VoidCallback bell) {
  final top = MediaQuery.of(c).padding.top;
  const white = Colors.white;
  return SizedBox(
      height: top + 250,
      child: DecoratedBox(
          decoration: const BoxDecoration(gradient: grad),
          child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: Swoosh())),
            Positioned(right: 8, bottom: 26, width: 165, child: Image.asset('hero.png')),
            Positioned(
                right: 12,
                top: top + 8,
                child: IconButton(
                    onPressed: bell,
                    icon: const Badge(backgroundColor: Colors.red, smallSize: 10,
                        child: Icon(Icons.notifications, color: white, size: 30)))),
            Positioned(
                left: 24,
                right: 150,
                top: top + 58,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FittedBox(child: Text('Halo, $name! 👋',
                      style: const TextStyle(color: white, fontSize: 34, fontWeight: FontWeight.w900))),
                  const SizedBox(height: 10),
                  Row(children: [
                    const Icon(Icons.calendar_month, color: white, size: 20),
                    const SizedBox(width: 8),
                    Text(date, style: const TextStyle(color: white, fontSize: 15)),
                  ]),
                  const SizedBox(height: 8),
                  const Text('Terus semangat hari ini!',
                      style: TextStyle(color: white, fontStyle: FontStyle.italic, fontSize: 15)),
                  Container(width: 130, height: 3, margin: const EdgeInsets.only(top: 4, left: 60),
                      color: const Color(0xFFFFB81C)),
                ])),
          ])));
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Notif.init();
  await loadAccount();
  runApp(ValueListenableBuilder<bool>(
      valueListenable: themeDark,
      builder: (_, isDark, __) => MaterialApp(
          title: 'Whilora',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
              fontFamily: 'Figtree',
              colorScheme: ColorScheme.fromSeed(
                  seedColor: ungu, brightness: isDark ? Brightness.dark : Brightness.light),
              scaffoldBackgroundColor: Color(isDark ? 0xFF0E1228 : 0xFFF6F5FE),
              appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white)),
          builder: (context, child) => ValueListenableBuilder<String?>(
              valueListenable: session,
              builder: (_, email, __) => email != null
                  ? child!
                  : Navigator(onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => const LoginPage()))),
          home: const Shell())));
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
        title: Text(i.title, style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
        subtitle: Text(
            i.isTask
                ? 'Prioritas ${['Rendah', 'Sedang', 'Tinggi'][i.priority]}\nDeadline: ${fmt(i.at)}'
                : '${fmt(i.at)}\n${i.location.isEmpty ? i.category : i.location}',
            style: TextStyle(color: i.late ? Colors.red : ink)),
        onTap: () => edit(i),
      ));

  Widget stat(int n, String label, Color color, IconData icon, int to) => Expanded(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: InkWell(
              onTap: () => setState(() => tab = to),
              child: Ink(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [shade(Colors.white), color.withAlpha(45)]),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [BoxShadow(color: Color(0x1A062A78), blurRadius: 12, offset: Offset(0, 5))]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(backgroundColor: color, foregroundColor: Colors.white, child: Icon(icon)),
                    const SizedBox(height: 8),
                    Text('$n', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: ink)),
                    Row(children: [
                      Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: ink))),
                      Icon(Icons.arrow_circle_right, size: 22, color: color),
                    ]),
                  ])))));

  Widget big(String icon, String title, String sub, bool blue, int to) => Expanded(
      child: Padding(
          padding: const EdgeInsets.all(6),
          child: InkWell(
              onTap: () => setState(() => tab = to),
              child: Ink(
                  height: 175,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: blue ? [navy, ungu] : const [Color(0xFFFFF3D6), Color(0xFFFFD36B)]),
                      borderRadius: BorderRadius.circular(24)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(icon, style: const TextStyle(fontSize: 44)),
                    const Spacer(),
                    Row(children: [
                      const Spacer(),
                      CircleAvatar(radius: 14, backgroundColor: blue ? Colors.white : navy,
                          child: Icon(Icons.chevron_right, color: blue ? navy : Colors.white)),
                    ]),
                    Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: blue ? Colors.white : navy)),
                    Text(sub, style: TextStyle(fontSize: 12, color: blue ? Colors.white : navy)),
                  ])))));

  Widget home() {
    final now = DateTime.now();
    final tasks = items.where((i) => i.isTask).toList();
    final events = items.where((i) => i.kind == 'jadwal').toList();
    final active = tasks.where((i) => !i.done).toList();
    final next = events.where((i) => i.at.isAfter(now)).take(2);
    return ListView(padding: const EdgeInsets.only(bottom: 20), children: [
      homeHeader(context, userName.split(' ').first, fmt(now), () => setState(() => tab = 1)),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(children: [
            stat(events.where((i) => DateUtils.isSameDay(i.at, now)).length, 'Agenda', ungu, Icons.calendar_month, 1),
            stat(active.length, 'Tugas Aktif', orange, Icons.check, 2),
            stat(active.where((i) => !i.late && i.at.difference(now).inDays < 3).length, 'Deadline', teal, Icons.schedule, 2),
          ])),
      head('Kegiatan Berikutnya', 'Lihat Semua', () => setState(() => tab = 1)),
      if (next.isEmpty)
        panel(ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: const SizedBox(
                width: 62,
                child: Row(children: [
                  Icon(Icons.calendar_month, color: navy, size: 42),
                  Spacer(),
                  SizedBox(height: 46, child: VerticalDivider(width: 2)),
                ])),
            title: Text('Belum ada kegiatan.', style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
            subtitle: const Text('Ketuk untuk menambah kegiatan baru.'),
            trailing: const CircleAvatar(backgroundColor: Color(0xFFDCE8FF), child: Icon(Icons.add, color: ungu)),
            onTap: () => add('jadwal'))),
      ...next.map(tile),
      head('Progress Tugas'),
      panel(Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            ring(tasks.isEmpty ? 0 : (tasks.length - active.length) / tasks.length, size: 110, color: ungu),
            const SizedBox(width: 14),
            const SizedBox(height: 100, child: VerticalDivider()),
            const SizedBox(width: 14),
            Expanded(child: Text('☑️ ${tasks.length - active.length} dari ${tasks.length} tugas selesai\n\nAyo mulai selesaikan tugasmu! 🚀',
                style: TextStyle(fontWeight: FontWeight.w700, color: ink))),
          ]))),
      head('Jelajahi'),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(children: [
            big('🎓', 'Belajar', 'Tingkatkan ilmu dan pengetahuanmu', true, 3),
            big('📖', 'Profil', 'Lihat profil dan pencapaianmu', false, 4),
          ])),
      head('Lainnya'),
      panel(ListTile(
          leading: const Text('🎓', style: TextStyle(fontSize: 32)),
          title: Text('Kuliah & Action Plan', style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
          subtitle: const Text('Tugas per semester dan rencana ke depan'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SemesterPage())))),
      panel(ListTile(
          leading: const Text('🧠', style: TextStyle(fontSize: 32)),
          title: Text('Latihan Otak', style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
          subtitle: const Text('Hitung cepat dan logika angka'),
          trailing: const Icon(Icons.play_circle_fill, color: ungu, size: 34),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BrainPage())))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // bangun ulang saat tema berubah
    return Scaffold(
        body: [
          home(),
          SchedulePage(items, tile, (d) => add('jadwal', d)),
          TaskPage(items, tile, () => add('tugas')),
          LearnPage(items),
          ProfilePage(items),
        ][tab],
        bottomNavigationBar: NavigationBar(
          backgroundColor: shade(Colors.white),
          indicatorColor: shade(lilac),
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
}
