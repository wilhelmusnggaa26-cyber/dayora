import 'dart:convert';
import 'package:flutter/material.dart';
import 'account.dart';
import 'main.dart';

// matkul|hari|jam|tugas^tugas  (awalan * = sudah selesai)
const _uts = [
  'Persamaan Diferensial|Senin|09:00 - 11:30|*PD Kelompok^*Kelompok^*Kelompok^*Kelompok^Kelompok',
  'Sistem Linier|Senin|01:00 - 16:40|*Soal tentang Laplace (6 soal)',
  'Kewarganegaraan|Selasa|07:00 - 08:40|Presentasi kelompok 11',
  'Keselamatan & Kesehatan Kerja|Selasa|10:00 - 11:40|Coursera',
  'Sistem Mikroprosesor|Selasa|12:00 - 14:00|Instal Microchip Studio dan USB ASP (60) + Program Blinking (20) + Pertanyaan (20)^*Program Running LED (60) + Running LED dan Push Button (20) + Pertanyaan (20)^*7 segmen counter up (60) + 7 segmen dikendalikan push button (20) + Pertanyaan (20)^*7 segmen dikendalikan ADC up down + LED matrix up down left right + pertanyaan^LED Matrix plus dan array + LED Matrix array + up down ADC + pertanyaan',
  'Praktikum Rangkaian Logika|Rabu|09:00 - 12:00|Laprak Bab 1^Laprak Bab 2^Laprak Bab 3^Laprak Bab 4^Laprak Bab 5',
  'Praktikum Elektronika|Rabu|12:00 - 15:00|Pendahuluan Bab 0 dan 1^*Laprak Bab 1^*Pendahuluan Bab 2^*Pendahuluan Bab 3^Pendahuluan Bab 4',
  'Praktikum Rangkaian Listrik|Rabu|15:00 - 17:00|Pendahuluan Bab 1 dan Laprak Bab 1^Pendahuluan Bab 2 dan Laprak Bab 2^Pendahuluan Bab 3',
  'Agama Katolik|Jumat|07:00 - 08:40|',
  'Teori Medan Elektromagnetik|Jumat|13:00 - 14:40|Selesaikan soal di buku Hayt D4.1, D5.2, D4.3',
];
const _uasTasks = {'Praktikum Rangkaian Logika': 'Laprak Bab 3^Laprak Bab 4',
  'Praktikum Elektronika': 'Laprak Bab 3', 'Praktikum Rangkaian Listrik': 'Laprak Bab 3^Laprak Bab 4'};

Map<String, dynamic> _course(String s, [String? tasks]) {
  final f = s.split('|');
  return {'name': f[0], 'day': f[1], 'time': f[2], 'tasks': [
    for (final t in (tasks ?? f[3]).split('^'))
      if (t.isNotEmpty) {'t': t.replaceFirst('*', ''), 'd': tasks == null && t.startsWith('*')}
  ]};
}

Map<String, dynamic> _empty() => {'UTS': [], 'UAS': [], 'Action Plan': []};

class SemesterPage extends StatefulWidget {
  const SemesterPage({super.key});
  @override
  State<SemesterPage> createState() => _SemesterState();
}

class _SemesterState extends State<SemesterPage> {
  String get key => 'sem:${session.value}';
  late Map<String, dynamic> data =
      jsonDecode(prefs.getString(key) ?? '{"Semester 4":{"UTS":[],"UAS":[],"Action Plan":[]}}');
  late String sem = data.keys.first;
  String part = 'UTS';
  List get list => data[sem][part] as List;

  void change(VoidCallback f) {
    setState(f);
    prefs.setString(key, jsonEncode(data));
  }

  /// Dialog isian. Mengembalikan null jika dibatalkan.
  Future<List<String>?> ask(String title, List<String> labels, [List<String>? values]) {
    final c = [for (var i = 0; i < labels.length; i++) TextEditingController(text: values?[i] ?? '')];
    return showDialog<List<String>>(
        context: context,
        builder: (d) => AlertDialog(
                title: Text(title),
                content: SingleChildScrollView(child: Column(children: [
                  for (var i = 0; i < c.length; i++) input(c[i], labels[i])
                ])),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
                  FilledButton(
                      onPressed: () {
                        if (c[0].text.trim().isNotEmpty) Navigator.pop(d, [for (final x in c) x.text.trim()]);
                      },
                      child: const Text('Simpan')),
                ]));
  }

  Future<void> addSemester() async {
    final r = await ask('Semester baru', ['Nama, misalnya Semester 5']);
    if (r == null) return;
    change(() {
      data.putIfAbsent(r[0], _empty);
      sem = r[0];
    });
  }

  Future<void> renameSemester() async {
    final r = await ask('Ubah nama semester', ['Nama'], [sem]);
    if (r == null || data.containsKey(r[0])) return;
    change(() {
      data[r[0]] = data.remove(sem);
      sem = r[0];
    });
  }

  Future<void> add() async {
    final plan = part == 'Action Plan';
    final r = await ask(plan ? 'Rencana baru' : 'Mata kuliah baru',
        plan ? ['Rencana (boleh dengan target waktu)'] : ['Nama mata kuliah', 'Hari', 'Jam']);
    if (r == null) return;
    change(() => list.add(plan ? {'t': r[0], 'd': false} : {'name': r[0], 'day': r[1], 'time': r[2], 'tasks': []}));
  }

  /// Baris bercentang. Tekan lama untuk mengubah; kosongkan lewat ikon hapus.
  Widget check(List from, Map item) => CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      value: item['d'],
      title: Text(item['t']),
      subtitle: Text(item['d'] ? 'Sudah' : 'Belum', style: TextStyle(color: item['d'] ? teal : Colors.red)),
      onChanged: (v) => change(() => item['d'] = v),
      secondary: PopupMenuButton<bool>(
          onSelected: (delete) async {
            if (delete) return change(() => from.remove(item));
            final r = await ask('Ubah', ['Isi'], [item['t']]);
            if (r != null) change(() => item['t'] = r[0]);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: false, child: Text('Ubah')),
            PopupMenuItem(value: true, child: Text('Hapus')),
          ]));

  Widget course(Map c) {
    final tasks = c['tasks'] as List;
    return panel(ExpansionTile(
        key: ValueKey('$sem$part${c['name']}'),
        title: Text(c['name'], style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
        subtitle: Text('${c['day']} • ${c['time']}\n${tasks.where((t) => t['d']).length}/${tasks.length} tugas selesai'),
        children: [
          for (final t in tasks) check(tasks, t),
          Wrap(children: [
            TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Tugas'),
                onPressed: () async {
                  final r = await ask('Tugas baru', ['Isi tugas']);
                  if (r != null) change(() => tasks.add({'t': r[0], 'd': false}));
                }),
            TextButton(
                onPressed: () async {
                  final r = await ask('Ubah mata kuliah', ['Nama', 'Hari', 'Jam'], [c['name'], c['day'], c['time']]);
                  if (r != null) change(() => c.addAll({'name': r[0], 'day': r[1], 'time': r[2]}));
                },
                child: const Text('Ubah')),
            TextButton(
                onPressed: () async {
                  final r = await ask('Hapus? Ketik HAPUS', ['HAPUS']);
                  if (r != null && r[0] == 'HAPUS') change(() => list.remove(c));
                },
                child: const Text('Hapus matkul', style: TextStyle(color: Colors.red))),
          ]),
        ]));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Kuliah & Action Plan'), actions: [
        IconButton(tooltip: 'Ubah nama', icon: const Icon(Icons.edit), onPressed: renameSemester),
        IconButton(tooltip: 'Tambah semester', icon: const Icon(Icons.library_add), onPressed: addSemester),
      ]),
      floatingActionButton: FloatingActionButton(onPressed: add, child: const Icon(Icons.add)),
      body: ListView(padding: const EdgeInsets.only(top: 8, bottom: 90), children: [
        panel(Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButton<String>(
                isExpanded: true,
                underline: const SizedBox(),
                value: sem,
                items: [for (final s in data.keys) DropdownMenuItem(value: s, child: Text(s))],
                onChanged: (v) => setState(() => sem = v!)))),
        Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<String>(
                segments: [for (final p in _empty().keys) ButtonSegment(value: p, label: Text(p))],
                selected: {part},
                onSelectionChanged: (v) => setState(() => part = v.first))),
        if (sem == 'Semester 4' && data[sem]['UTS'].isEmpty && data[sem]['UAS'].isEmpty)
          Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                  onPressed: () => change(() {
                        data[sem]['UTS'] = [for (final s in _uts) _course(s)];
                        data[sem]['UAS'] = [
                          for (final s in _uts)
                            _course(s.startsWith('Sistem Mikro') ? s.replaceFirst('12:00 - 14:00', '14:00 - 15:40') : s,
                                _uasTasks[s.split('|')[0]] ?? '')
                        ];
                      }),
                  child: const Text('Isi data Semester 4 saya'))),
        if (list.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('Belum ada data. Ketuk + untuk menambah.'))),
        for (final x in list)
          if (part == 'Action Plan') panel(check(list, x)) else course(x),
      ]));
}
