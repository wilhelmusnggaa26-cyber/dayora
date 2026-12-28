import 'package:flutter/material.dart';
import 'main.dart';

const kana = {'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o', 'か': 'ka', 'き': 'ki',
  'く': 'ku', 'け': 'ke', 'こ': 'ko', 'さ': 'sa', 'し': 'shi', 'す': 'su', 'せ': 'se', 'そ': 'so'};
const english = {'schedule': 'jadwal', 'deadline': 'tenggat', 'lecture': 'kuliah',
  'assignment': 'tugas', 'meeting': 'rapat', 'library': 'perpustakaan', 'research': 'penelitian',
  'internship': 'magang', 'circuit': 'rangkaian', 'voltage': 'tegangan', 'improve': 'meningkatkan'};

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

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
  Widget build(BuildContext context) => SafeArea(
          child: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Ayo belajar! 🚀',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: navy)),
        const SizedBox(height: 20),
        card(context, 'あ', 'Hiragana', 'Tebak cara bacanya', [ungu, Color(0xFFE4668F)], kana),
        card(context, 'Aa', 'English', 'Kosakata kampus', [teal, Color(0xFF3B82F6)], english),
      ]));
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
      });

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
            if (over) Text('Skor: $score dari ${n + 1}', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: next, child: Text(over ? 'Selesai' : 'Lanjut')),
          ],
        ]),
      );
}
