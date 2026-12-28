import 'package:flutter/material.dart';
import 'data.dart';
import 'form.dart';
import 'learn.dart';
import 'notif.dart';

const navy = Color(0xFF14213D), ungu = Color(0xFF6C4AB6), teal = Color(0xFF1A9E96);
const lilac = Color(0xFFEFE9FB), mint = Color(0xFFE2F5F2), peach = Color(0xFFFFEDE3);

String fmt(DateTime d) {
  String p(int n) => n.toString().padLeft(2, '0');
  return '${p(d.day)}/${p(d.month)}/${d.year} ${p(d.hour)}:${p(d.minute)}';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Notif.init();
  runApp(MaterialApp(
    title: 'DAYORA',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: ungu, primary: ungu, secondary: teal),
        scaffoldBackgroundColor: const Color(0xFFF7F6FC),
        appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white),
        inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)))),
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
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ItemForm(i)));
    load();
  }

  void add(String kind) => edit(Item(
      kind: kind,
      category: categories[kind]!.first,
      at: DateTime.now().add(const Duration(hours: 2))));

  Widget box(Color color, Widget child) => Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Material(type: MaterialType.transparency, child: child));

  Widget tile(Item i) => box(
      Colors.white,
      ListTile(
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
            : const CircleAvatar(
                backgroundColor: mint, child: Icon(Icons.event, color: teal)),
        title: Text(i.title,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: navy,
                decoration: i.done ? TextDecoration.lineThrough : null)),
        subtitle: Text('${i.category} • ${fmt(i.at)}${i.isTask ? '\n${i.statusText}' : ''}',
            style: TextStyle(color: i.late ? Colors.red : Colors.black54)),
        onTap: () => edit(i),
      ));

  Widget empty(IconData icon, String text) => box(
      lilac,
      Padding(
        padding: const EdgeInsets.all(20),
        child: Row(children: [
          Icon(icon, color: ungu, size: 36),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(color: navy))),
        ]),
      ));

  Widget head(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
      child: Text(t,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: navy)));

  Widget stat(String n, String label, Color color, IconData icon) => Expanded(
      child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Colors.white, color]),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [BoxShadow(color: Color(0x1F6C4AB6), blurRadius: 14, offset: Offset(0, 6))]),
          child: Column(children: [
            Icon(icon, color: navy),
            Text(n,
                style: const TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w900, color: navy)),
            Text(label, style: const TextStyle(fontSize: 12, color: navy)),
          ])));

  Widget quick(String label, IconData icon, Color color, String kind) => Expanded(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: color,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () => add(kind),
              icon: Icon(icon),
              label: Text(label))));

  Widget home() {
    final now = DateTime.now();
    final greet = now.hour < 11 ? 'Selamat pagi' : now.hour < 15 ? 'Selamat siang'
        : now.hour < 18 ? 'Selamat sore' : 'Selamat malam';
    final tasks = items.where((i) => i.isTask).toList();
    final done = tasks.where((i) => i.done).length;
    final ratio = tasks.isEmpty ? 0.0 : done / tasks.length;
    final today = items.where((i) => !i.isTask && DateUtils.isSameDay(i.at, now)).toList();
    final soon = tasks
        .where((i) => !i.done && !i.late && i.at.difference(now).inDays < 3)
        .toList();
    final late = tasks.where((i) => i.late).length;
    return ListView(padding: const EdgeInsets.only(bottom: 90), children: [
      Container(
        padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 24, 24, 28),
        decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [navy, ungu]),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$greet 👋',
              style: const TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
          Text(fmt(now), style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          Center(
              child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: ratio),
                  duration: const Duration(milliseconds: 900),
                  builder: (_, v, __) => Stack(alignment: Alignment.center, children: [
                        SizedBox(
                            width: 140,
                            height: 140,
                            child: CircularProgressIndicator(
                                value: v,
                                strokeWidth: 14,
                                strokeCap: StrokeCap.round,
                                color: const Color(0xFF5FE0D4),
                                backgroundColor: Colors.white24)),
                        Text('${(v * 100).round()}%\nselesai',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800)),
                      ]))),
        ]),
      ),
      const SizedBox(height: 16),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            stat('${tasks.length - done}', 'Tugas aktif', lilac, Icons.assignment),
            stat('${today.length}', 'Jadwal hari ini', mint, Icons.today),
            stat('$late', 'Terlambat', peach, Icons.warning_amber),
          ])),
      const SizedBox(height: 12),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            quick('Tugas', Icons.add_task, ungu, 'tugas'),
            quick('Jadwal', Icons.event_available, teal, 'jadwal'),
          ])),
      head('Jadwal hari ini'),
      if (today.isEmpty) empty(Icons.wb_sunny, 'Belum ada kegiatan hari ini.'),
      ...today.map(tile),
      head('Deadline mendekat'),
      if (soon.isEmpty) empty(Icons.celebration, 'Tidak ada deadline dalam 3 hari.'),
      ...soon.map(tile),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final list = items.where((i) => i.isTask == (tab == 2)).toList();
    return Scaffold(
      appBar: tab == 0 || tab == 3 ? null : AppBar(title: Text(tab == 1 ? 'Jadwal' : 'Tugas')),
      body: tab == 0
          ? home()
          : tab == 3
          ? const LearnPage()
          : ListView(padding: const EdgeInsets.only(top: 8, bottom: 90), children: [
              if (list.isEmpty) empty(Icons.inbox, 'Masih kosong. Tekan + untuk menambah.'),
              ...list.map(tile),
            ]),
      floatingActionButton: tab == 0 || tab == 3
          ? null
          : FloatingActionButton(
              onPressed: () => add(tab == 1 ? 'jadwal' : 'tugas'),
              child: const Icon(Icons.add)),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: lilac,
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Schedule'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.school), label: 'Learning'),
        ],
      ),
    );
  }
}
