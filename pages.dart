import 'package:flutter/material.dart';
import 'data.dart';
import 'learn.dart';
import 'main.dart';

typedef Tile = Widget Function(Item);

class SchedulePage extends StatefulWidget {
  final List<Item> items;
  final Tile tile;
  final void Function(DateTime) add;
  const SchedulePage(this.items, this.tile, this.add, {super.key});
  @override
  State<SchedulePage> createState() => _ScheduleState();
}

class _ScheduleState extends State<SchedulePage> {
  int mode = 2;
  DateTime sel = DateUtils.dateOnly(DateTime.now());

  void move(int s) => setState(() => sel = mode == 2
      ? DateTime(sel.year, sel.month + s, 1)
      : DateTime(sel.year, sel.month, sel.day + s * (mode == 1 ? 7 : 1)));

  Widget day(DateTime d) {
    final on = DateUtils.isSameDay(d, sel);
    final has = widget.items.any((i) => i.kind == 'jadwal' && DateUtils.isSameDay(i.at, d));
    return InkWell(
        onTap: () => setState(() => sel = d),
        child: Container(
            margin: const EdgeInsets.all(3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: on ? ungu : has ? lilac : null),
            child: Text('${d.day}', style: TextStyle(color: on ? Colors.white : navy))));
  }

  @override
  Widget build(BuildContext context) {
    final monday = DateTime(sel.year, sel.month, sel.day - sel.weekday + 1);
    final first = DateTime(sel.year, sel.month, 1);
    final events = widget.items.where((i) {
      if (i.kind != 'jadwal') return false;
      if (mode != 1) return DateUtils.isSameDay(i.at, sel);
      return !i.at.isBefore(monday) &&
          i.at.isBefore(DateTime(monday.year, monday.month, monday.day + 7));
    }).toList();
    const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
      'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return ListView(padding: const EdgeInsets.only(bottom: 20), children: [
      header(context, 'Kalender', null, '🗓️'),
      Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Harian')),
                ButtonSegment(value: 1, label: Text('Mingguan')),
                ButtonSegment(value: 2, label: Text('Bulanan')),
              ],
              selected: {mode},
              onSelectionChanged: (v) => setState(() => mode = v.first))),
      panel(Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            Row(children: [
              IconButton(onPressed: () => move(-1), icon: const Icon(Icons.chevron_left)),
              Expanded(child: Text(
                  '${mode == 0 ? '${sel.day} ' : ''}${months[sel.month - 1]} ${sel.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800))),
              IconButton(onPressed: () => move(1), icon: const Icon(Icons.chevron_right)),
            ]),
            if (mode != 0)
              GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final h in ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])
                      Center(child: Text(h, style: const TextStyle(fontSize: 12))),
                    if (mode == 2) for (var i = 1; i < first.weekday; i++) const SizedBox(),
                    if (mode == 2)
                      for (var d = 1; d <= DateUtils.getDaysInMonth(sel.year, sel.month); d++)
                        day(DateTime(sel.year, sel.month, d))
                    else
                      for (var d = 0; d < 7; d++)
                        day(DateTime(monday.year, monday.month, monday.day + d)),
                  ]),
          ]))),
      ...events.map(widget.tile),
      Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
              onPressed: () => widget.add(sel.add(const Duration(hours: 9))),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Kegiatan'))),
    ]);
  }
}

class TaskPage extends StatelessWidget {
  final List<Item> items;
  final Tile tile;
  final VoidCallback add;
  const TaskPage(this.items, this.tile, this.add, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = items.where((i) => i.isTask).toList();
    Widget list(Iterable<Item> l) => ListView(children: [
          if (l.isEmpty)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('🎉 Kosong'))),
          ...l.map(tile),
        ]);
    return DefaultTabController(
        length: 3,
        child: Column(children: [
          header(context, 'Tugas Saya', null, '✅'),
          const TabBar(tabs: [Tab(text: 'Aktif'), Tab(text: 'Selesai'), Tab(text: 'Terlambat')]),
          Expanded(child: TabBarView(children: [
            list(t.where((i) => !i.done && !i.late)),
            list(t.where((i) => i.done)),
            list(t.where((i) => i.late)),
          ])),
          Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                  onPressed: add, icon: const Icon(Icons.add), label: const Text('Tambah Tugas'))),
        ]));
  }
}

class ProfilePage extends StatelessWidget {
  final List<Item> items;
  const ProfilePage(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = items.where((i) => i.isTask).toList();
    final done = tasks.where((i) => i.done).length;
    final now = DateTime.now();
    final week = [
      for (var d = 6; d >= 0; d--) DateTime(now.year, now.month, now.day - d)
    ];
    final xp = [
      for (final d in week)
        items.where((i) => i.kind == 'quiz' && DateUtils.isSameDay(i.at, d))
            .fold<int>(0, (a, i) => a + i.status * 10)
    ];
    final top = xp.fold<int>(10, (a, b) => b > a ? b : a);
    return ListView(padding: const EdgeInsets.only(bottom: 20), children: [
      header(context, 'Statistik Saya', 'Whily • ${totalXp(items)} XP', '🏆'),
      panel(Padding(
          padding: const EdgeInsets.all(18),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            Text('${items.where((i) => i.kind == 'jadwal').length}\nKegiatan', textAlign: TextAlign.center),
            Text('$done\nTugas Selesai', textAlign: TextAlign.center),
            ring(tasks.isEmpty ? 0 : done / tasks.length, size: 70),
          ]))),
      head('XP 7 Hari Terakhir'),
      panel(Padding(
          padding: const EdgeInsets.all(16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var k = 0; k < 7; k++)
              Expanded(child: Column(children: [
                Text('${xp[k]}', style: const TextStyle(fontSize: 11)),
                Container(
                    height: 4 + 100 * xp[k] / top,
                    margin: const EdgeInsets.all(5),
                    decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(8))),
                Text('${week[k].day}'),
              ])),
          ]))),
    ]);
  }
}
