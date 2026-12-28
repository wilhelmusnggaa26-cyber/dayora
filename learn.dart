import 'package:flutter/material.dart';
import 'data.dart';
import 'main.dart';
import 'notif.dart';

const kana = {'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o', 'か': 'ka', 'き': 'ki',
  'く': 'ku', 'け': 'ke', 'こ': 'ko', 'さ': 'sa', 'し': 'shi', 'す': 'su', 'せ': 'se', 'そ': 'so'};
const english = {'schedule': 'jadwal', 'deadline': 'tenggat', 'lecture': 'kuliah',
  'assignment': 'tugas', 'meeting': 'rapat', 'library': 'perpustakaan', 'research': 'penelitian',
  'internship': 'magang', 'circuit': 'rangkaian', 'voltage': 'tegangan', 'improve': 'meningkatkan'};

int totalXp(List<Item> items) =>
    items.where((i) => i.kind == 'quiz').fold(0, (a, i) => a + i.status * 10);

class LearnPage extends StatelessWidget {
  final List<Item> items;
  const LearnPage(this.items, {super.key});

  Widget progress(String name, Color color) {
    final q = items.where((i) => i.kind == 'quiz' && i.category == name);
    final right = q.fold<int>(0, (a, i) => a + i.status);
    final all = q.fold<int>(0, (a, i) => a + i.priority);
    final v = all == 0 ? 0.0 : right / all;
    return panel(ListTile(
        title: Text('$name  ${(v * 100).round()}% benar'),
        subtitle: LinearProgressIndicator(value: v, minHeight: 9, color: color)));
  }

  Widget card(BuildContext c, String big, String title, String sub, List<Color> colors,
          Map<String, String> bank) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: InkWell(
          onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => Quiz(title, bank))),
          child: Ink(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(28)),
            child: Row(children: [
              Text(big, style: const TextStyle(fontSize: 56, color: Colors.white)),
              const SizedBox(width: 20),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                Text(sub, style: const TextStyle(color: Colors.white)),
              ])),
              const Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 20), children: [
        header(context, 'Learn. Practice. Grow.', 'Level ${1 + totalXp(items) ~/ 200} • ${totalXp(items)} XP', '🦉'),
        const SizedBox(height: 16),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [
              card(context, '🇬🇧', 'English', 'English Academy', [ungu, const Color(0xFF3B82F6)], english),
              card(context, '🇯🇵', 'Japanese', 'Hiragana', [const Color(0xFFE4668F), orange], kana),
            ])),
        head('Progress Belajar'),
        progress('English', ungu),
        progress('Japanese', teal),
      ]);
}

class Quiz extends StatefulWidget {
  final String title;
  final Map<String, String> bank;
  const Quiz(this.title, this.bank, {super.key});
  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  late final questions = widget.bank.keys.toList()..shuffle();
  int n = 0, score = 0, hearts = 3;
  String? picked;
  late List<String> options = makeOptions();

  String get answer => widget.bank[questions[n]]!;
  List<String> makeOptions() {
    final wrong = widget.bank.values.where((v) => v != answer).toList()..shuffle();
    return [answer, ...wrong.take(3)]..shuffle();
  }

  bool get over => hearts == 0 || (picked != null && n == 9);

  void pick(String v) => setState(() {
        picked = v;
        v == answer ? score++ : hearts--;
        if (over) save();
      });

  Future<void> save() async {
    await Store.save(Item(
        kind: 'quiz', category: widget.title, at: DateTime.now(), status: score, priority: n + 1));
    Notif.changed.value++;
  }

  void next() {
    if (over) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      n++;
      picked = null;
      options = makeOptions();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('${widget.title}   ${'❤️' * hearts}')),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          LinearProgressIndicator(
              value: (n + 1) / 10, minHeight: 12, borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 40),
          Center(
              child: Text(questions[n],
                  style: const TextStyle(
                      fontSize: 56, fontWeight: FontWeight.w800, color: navy))),
          const SizedBox(height: 32),
          for (final o in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FilledButton(
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(18),
                    backgroundColor: picked == null
                        ? lilac
                        : o == answer ? Colors.green.shade200
                        : o == picked ? Colors.red.shade200 : lilac,
                    foregroundColor: navy),
                onPressed: () {
                  if (picked == null) pick(o);
                },
                child: Text(o, style: const TextStyle(fontSize: 20)),
              ),
            ),
          if (picked != null) ...[
            Text(
                picked == answer
                    ? 'Benar! 🎉'
                    : 'Kurang tepat. ${questions[n]} = $answer',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            if (over)
              Text('🏆\nHebat! +${score * 10} XP\nSkor: $score dari ${n + 1}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: orange)),
            const SizedBox(height: 12),
            FilledButton(onPressed: next, child: Text(over ? 'Selesai' : 'Lanjut')),
          ],
        ]),
      );
}
