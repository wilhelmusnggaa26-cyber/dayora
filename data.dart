import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Satu entri: tugas atau jadwal.
class Item {
  int? id;
  String kind, title, category, location, note; // kind: tugas | jadwal
  DateTime at; // deadline tugas / mulai kegiatan
  DateTime? end;
  int status, priority, custom; // custom: pengingat N menit sebelumnya
  Item({this.id, required this.kind, this.title = '', required this.category,
      this.location = '', this.note = '', required this.at, this.end,
      this.status = 0, this.priority = 1, this.custom = 0});

  bool get isTask => kind == 'tugas';
  bool get done => status == 2;
  bool get late => isTask && !done && at.isBefore(DateTime.now());
  String get statusText =>
      late ? 'Terlambat' : ['Belum dikerjakan', 'Sedang dikerjakan', 'Selesai'][status];

  Map<String, Object?> toMap() => {
        'id': id, 'kind': kind, 'title': title, 'category': category,
        'location': location, 'note': note, 'at': at.millisecondsSinceEpoch,
        'finish': end?.millisecondsSinceEpoch, 'status': status,
        'priority': priority, 'custom': custom,
      };

  factory Item.fromMap(Map<String, Object?> m) => Item(
        id: m['id'] as int, kind: m['kind'] as String, title: m['title'] as String,
        category: m['category'] as String, location: m['location'] as String,
        note: m['note'] as String,
        at: DateTime.fromMillisecondsSinceEpoch(m['at'] as int),
        end: m['finish'] == null ? null : DateTime.fromMillisecondsSinceEpoch(m['finish'] as int),
        status: m['status'] as int, priority: m['priority'] as int,
        custom: m['custom'] as int,
      );
}

/// Akses SQLite (offline).
class Store {
  static Database? _db;
  static Future<Database> get db async => _db ??= await openDatabase(
        join(await getDatabasesPath(), 'dayora.db'),
        version: 1,
        onCreate: (d, _) => d.execute(
            'CREATE TABLE items(id INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT, '
            'title TEXT, category TEXT, location TEXT, note TEXT, at INTEGER, '
            'finish INTEGER, status INTEGER, priority INTEGER, custom INTEGER)'),
      );

  static Future<List<Item>> all() async =>
      (await (await db).query('items', orderBy: 'at')).map(Item.fromMap).toList();

  static Future<Item?> find(int id) async {
    final r = await (await db).query('items', where: 'id=?', whereArgs: [id]);
    return r.isEmpty ? null : Item.fromMap(r.first);
  }

  static Future<void> save(Item i) async {
    final d = await db;
    if (i.id == null) {
      i.id = await d.insert('items', i.toMap());
    } else {
      await d.update('items', i.toMap(), where: 'id=?', whereArgs: [i.id]);
    }
  }

  static Future<void> delete(int id) async =>
      (await db).delete('items', where: 'id=?', whereArgs: [id]);
}
