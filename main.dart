import 'package:flutter/material.dart';
import 'data.dart';
import 'form.dart';
import 'notif.dart';

const navy = Color(0xFF14213D), ungu = Color(0xFF6C4AB6), teal = Color(0xFF1A9E96);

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
        scaffoldBackgroundColor: Colors.white,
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
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ItemForm(i)));
    load();
  }

  Widget tile(Item i) => ListTile(
        leading: i.isTask
            ? Checkbox(
                value: i.done,
                onChanged: (v) async {
                  i.status = v! ? 2 : 0;
                  await Store.save(i);
                  await Notif.schedule(i);
                  load();
                })
            : const Icon(Icons.event, color: teal),
        title: Text(i.title),
        subtitle: Text('${i.category}, ${fmt(i.at)}${i.isTask ? '\n${i.statusText}' : ''}',
            style: TextStyle(color: i.late ? Colors.red : null)),
        onTap: () => edit(i),
      );

  Widget home() {
    final now = DateTime.now();
    final greet = now.hour < 11 ? 'Selamat pagi' : now.hour < 15 ? 'Selamat siang'
        : now.hour < 18 ? 'Selamat sore' : 'Selamat malam';
    final tasks = items.where((i) => i.isTask).toList();
    final done = tasks.where((i) => i.done).length;
    final today = items.where((i) => !i.isTask && DateUtils.isSameDay(i.at, now)).toList();
    final soon = tasks.where((i) => !i.done && !i.late &&
        i.at.difference(now).inDays < 3).toList();
    final next = items.where((i) => !i.isTask && i.at.isAfter(now)).take(1);
    Widget head(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(t, style: const TextStyle(
            fontSize: 18, fontWeight: FontWeight.w700, color: navy)));
    return ListView(children: [
      head('$greet. ${fmt(now)}'),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${tasks.length - done} tugas aktif, $done selesai'),
          const SizedBox(height: 8),
          LinearProgressIndicator(
              value: tasks.isEmpty ? 0 : done / tasks.length, minHeight: 10),
        ]),
      ),
      head('Kegiatan berikutnya'),
      ...next.map(tile),
      head('Jadwal hari ini (${today.length})'),
      ...today.map(tile),
      head('Deadline mendekat (${soon.length})'),
      ...soon.map(tile),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final list = items.where((i) => i.isTask == (tab == 2)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(['DAYORA', 'Jadwal', 'Tugas'][tab])),
      body: tab == 0
          ? home()
          : list.isEmpty
              ? const Center(child: Text('Belum ada data. Tekan + untuk menambah.'))
              : ListView(children: list.map(tile).toList()),
      floatingActionButton: FloatingActionButton(
        onPressed: () => edit(Item(
            kind: tab == 1 ? 'jadwal' : 'tugas',
            category: categories[tab == 1 ? 'jadwal' : 'tugas']!.first,
            at: DateTime.now().add(const Duration(hours: 2)))),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Schedule'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
        ],
      ),
    );
  }
}
