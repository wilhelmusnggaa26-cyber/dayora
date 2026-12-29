import 'package:flutter/material.dart';
import 'data.dart';
import 'main.dart';
import 'notif.dart';

const categories = {
  'tugas': ['Tugas kuliah', 'Praktikum', 'Proyek', 'Organisasi', 'Magang', 'Kepanitiaan', 'Pribadi'],
  'jadwal': ['Kuliah', 'Magang', 'Program kerja', 'Rapat', 'Kepanitiaan', 'Shift', 'Akademik', 'Pribadi'],
};

/// Form tambah, edit, detail, dan hapus.
class ItemForm extends StatefulWidget {
  final Item item;
  const ItemForm(this.item, {super.key});
  @override
  State<ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<ItemForm> {
  final key = GlobalKey<FormState>();
  Item get i => widget.item;

  Future<DateTime?> pick(DateTime from) async {
    final d = await showDatePicker(context: context, initialDate: from,
        firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (d == null || !mounted) return null;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(from));
    return t == null ? null : DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  Widget field(String label, String value, void Function(String) set,
          {String? Function(String?)? check, TextInputType? type}) =>
      TextFormField(initialValue: value, decoration: InputDecoration(labelText: label),
          keyboardType: type, validator: check, onSaved: (v) => set(v!.trim()));

  Widget choice<T>(String label, T value, Map<T, String> opts, void Function(T) set) =>
      DropdownButtonFormField<T>(
          value: value,
          decoration: InputDecoration(labelText: label),
          items: [for (final e in opts.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
          onChanged: (v) => setState(() => set(v as T)));

  Future<void> save() async {
    if (!key.currentState!.validate()) return;
    key.currentState!.save();
    if (!i.isTask) {
      i.end ??= i.at.add(const Duration(hours: 1));
      if (!i.end!.isAfter(i.at)) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Waktu selesai harus setelah waktu mulai.')));
        return;
      }
    }
    await Store.save(i);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context, true);
    try {
      await Notif.schedule(i);
      messenger.showSnackBar(const SnackBar(content: Text('Tersimpan ✅')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Tersimpan, tetapi alarm gagal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(i.isTask ? 'Tugas' : 'Kegiatan'), actions: [
          if (i.id != null)
            IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete),
                onPressed: () async {
                  await Notif.cancel(i.id!);
                  await Store.delete(i.id!);
                  if (context.mounted) Navigator.pop(context);
                }),
        ]),
        body: Form(
          key: key,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            field('Nama', i.title, (v) => i.title = v,
                check: (v) => v!.trim().isEmpty ? 'Nama wajib diisi' : null),
            choice('Kategori', i.category, {for (final c in categories[i.kind]!) c: c},
                (v) => i.category = v),
            ListTile(
                title: Text(i.isTask ? 'Deadline' : 'Mulai'),
                subtitle: Text(fmt(i.at)),
                onTap: () async {
                  final d = await pick(i.at);
                  if (d != null) setState(() => i.at = d);
                }),
            if (!i.isTask) ...[
              ListTile(
                  title: const Text('Waktu selesai'),
                  subtitle: Text(fmt(i.end ?? i.at.add(const Duration(hours: 1)))),
                  onTap: () async {
                    final d = await pick(i.end ?? i.at);
                    if (d != null) setState(() => i.end = d);
                  }),
              field('Lokasi', i.location, (v) => i.location = v),
            ] else ...[
              choice('Prioritas', i.priority, {0: 'Rendah', 1: 'Sedang', 2: 'Tinggi'},
                  (v) => i.priority = v),
              choice('Status', i.status,
                  {0: 'Belum dikerjakan', 1: 'Sedang dikerjakan', 2: 'Selesai'},
                  (v) => i.status = v),
            ],
            field('Catatan', i.note, (v) => i.note = v),
            field('Pengingat khusus (menit sebelumnya, 0 = tidak ada)', '${i.custom}',
                (v) => i.custom = int.parse(v),
                type: TextInputType.number,
                check: (v) => (int.tryParse(v!.trim()) ?? -1) < 0 ? 'Isi angka 0 atau lebih' : null),
            const SizedBox(height: 24),
            FilledButton(onPressed: save, child: const Text('Simpan')),
          ]),
        ),
      );
}
