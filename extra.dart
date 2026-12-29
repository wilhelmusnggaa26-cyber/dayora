import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'code.dart';
import 'data.dart';
import 'main.dart';
import 'notif.dart';

// soal|jawaban benar|salah|salah|pembahasan
const grammar = {
  'A1 Pemula': ["She ___ a student.|is|are|am|She/he/it memakai is.", "They ___ in Jakarta.|live|lives|living|Subjek jamak memakai kata kerja dasar.", "I have ___ umbrella.|an|a|the two|an dipakai sebelum bunyi vokal.", "___ you like coffee?|Do|Does|Are|Pertanyaan present dengan you memakai Do.", "There ___ two books.|are|is|am|Benda jamak memakai are.", "He ___ to campus every day.|goes|go|going|Orang ketiga tunggal: kata kerja + s/es.", "This is ___ bag. (milik saya)|my|me|I|my adalah kata ganti kepemilikan.", "We ___ not tired.|are|is|am|We berpasangan dengan are."],
  'A2 Dasar': ["I ___ him yesterday.|met|meet|have meet|yesterday menandakan past tense.", "She is ___ than me.|taller|more tall|tallest|Perbandingan kata pendek: + er.", "Look! It ___.|is raining|rains|rained|Kejadian sedang berlangsung: is + V-ing.", "I ___ visit Bali next week.|will|did|have|Rencana masa depan memakai will.", "How ___ water do you drink?|much|many|few|water tidak bisa dihitung: much.", "He was ___ when I called.|sleeping|sleep|slept|Past continuous: was + V-ing.", "You ___ wear a helmet.|must|musts|must to|must diikuti kata kerja dasar.", "The class starts ___ 8 a.m.|at|on|in|at untuk jam."],
  'B1 Menengah': ["I ___ here since 2024.|have studied|study|studied|since memakai present perfect.", "If it rains, we ___ inside.|will stay|stayed|would stay|Conditional 1: if + present, will + V.", "The report ___ yesterday.|was submitted|submitted|is submit|Pasif lampau: was + V3.", "She enjoys ___ novels.|reading|to read|read|enjoy diikuti V-ing.", "The man ___ lives here is kind.|who|which|whose|who untuk orang.", "I decided ___ the club.|to join|joining|join|decide diikuti to + V.", "You've finished, ___?|haven't you|didn't you|aren't you|Question tag mengikuti kata bantu have.", "He is used to ___ early.|waking|wake|woke|be used to diikuti V-ing."],
  'B2 Mahir': ["If I ___ known, I would have helped.|had|have|would|Conditional 3: had + V3.", "By 2027, I ___ my degree.|will have finished|finish|have finished|Selesai sebelum waktu depan: future perfect.", "Not only ___ late, he forgot the file.|was he|he was|he is|Not only di awal memakai inversi.", "I wish I ___ more time.|had|have|will have|wish untuk keadaan sekarang memakai past.", "She suggested that he ___ a doctor.|see|sees|saw|Subjunctive memakai kata kerja dasar.", "___ the rain, we continued.|Despite|Although|Because|Despite diikuti kata benda.", "The circuit needs ___.|testing|to testing|test|need + V-ing bermakna pasif.", "Hardly had I arrived ___ it rained.|when|than|then|Pola: Hardly ... when."],
};
const stories = {
  'Cerita: The Late Bus': ["Raka missed the 7 a.m. bus. He borrowed a bike from his neighbour and reached campus just before the exam.\n\nHow did Raka get to campus?|By bike|By bus|On foot|Kalimat kedua: ia meminjam sepeda.", "Raka missed the 7 a.m. bus, borrowed a bike, and arrived just before the exam.\n\nWas he late for the exam?|No|Yes|There was no exam|just before the exam artinya tepat sebelum ujian."],
  'Cerita: Clean Campus': ["Every Friday, Maya and her friends collect plastic bottles. They sell them and use the money to buy new bins.\n\nWhat is the money for?|New bins|Snacks|Bus tickets|use the money to buy new bins.", "Every Friday, Maya and her friends collect plastic bottles.\n\nHow often do they collect?|Weekly|Daily|Monthly|Every Friday berarti seminggu sekali."],
  'Cerita: The Broken Lamp': ["Dimas checked the lamp. The bulb was fine, but one wire was loose. After he fixed it, the light came on.\n\nWhat was the problem?|A loose wire|A broken bulb|No electricity|The bulb was fine, jadi masalahnya kabel longgar."],
};

Widget tileCard(BuildContext c, String icon, String title, bool dark, Widget page) =>
    Expanded(child: Padding(
        padding: const EdgeInsets.all(6),
        child: Material(
            color: dark ? navy : shade(Colors.white),
            elevation: 3,
            shadowColor: const Color(0x552A3EB1),
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => page)),
                child: SizedBox(
                    height: 130,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(icon, style: const TextStyle(fontSize: 46)),
                      Text('$title  ›', style: TextStyle(color: dark ? Colors.white : ink, fontWeight: FontWeight.w800)),
                    ]))))));

Widget explore(BuildContext c) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 11),
    child: Column(children: [
      Row(children: [
        tileCard(c, '🎓', 'Grammar Level', true, const Levels('Grammar Level', grammar)),
        tileCard(c, '📖', 'Soal Cerita', false, const Levels('Soal Cerita', stories)),
      ]),
      Row(children: [
        tileCard(c, '💻', 'Coding', false, const CodeLab()),
        tileCard(c, '🔌', 'Lab Rangkaian', false, const CircuitLab()),
      ]),
      Row(children: [
        tileCard(c, '📚', 'Komik & Novel', false, const Library()),
        tileCard(c, '🎧', 'Musik', false, const Music()),
      ]),
    ]));

class Levels extends StatelessWidget {
  final String title;
  final Map<String, List<String>> data;
  const Levels(this.title, this.data, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(children: [
        header(context, title, 'Pilih dari yang mudah sampai yang sulit', '🎓'),
        head('Daftar Materi'),
        for (final (k, e) in data.entries.indexed)
          panel(ListTile(
              leading: CircleAvatar(backgroundColor: navy, foregroundColor: Colors.white, child: Text('${k + 1}')),
              title: Text(e.key, style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
              subtitle: Text('${e.value.length} soal dengan pembahasan'),
              trailing: const Icon(Icons.arrow_forward_ios, color: ungu),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Drill(e.key, e.value))))),
      ]));
}

class Drill extends StatefulWidget {
  final String title;
  final List<String> data;
  const Drill(this.title, this.data, {super.key});
  @override
  State<Drill> createState() => _DrillState();
}

class _DrillState extends State<Drill> {
  late final soal = [...widget.data]..shuffle();
  int n = 0, score = 0;
  String? picked;
  late List<String> options = mix();
  List<String> get q => soal[n].split('|');
  List<String> mix() => q.sublist(1, 4)..shuffle();

  Future<void> pick(String o) async {
    if (picked != null) return;
    setState(() {
      picked = o;
      if (o == q[1]) score++;
    });
    if (n == soal.length - 1) {
      await Store.save(Item(kind: 'quiz', category: 'Grammar', at: DateTime.now(), status: score, priority: soal.length));
      Notif.changed.value++;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(padding: const EdgeInsets.all(8), children: [
        LinearProgressIndicator(value: (n + 1) / soal.length, minHeight: 10),
        panel(Padding(padding: const EdgeInsets.all(22), child: Text(q[0], style: TextStyle(fontSize: 19, height: 1.5, color: ink)))),
        for (final o in options)
          panel(ListTile(title: Text(o), onTap: () => pick(o)),
              color: picked == null ? Colors.white : o == q[1] ? mint : o == picked ? const Color(0xFFFFE0E0) : Colors.white),
        if (picked != null) ...[
          panel(Padding(padding: const EdgeInsets.all(16), child: Text('${picked == q[1] ? '✅ Benar!' : '❌ Jawaban: ${q[1]}'}\n💡 ${q[4]}')), color: lilac),
          if (n == soal.length - 1) Center(child: Text('🏆 Skor $score dari ${soal.length}', style: const TextStyle(fontSize: 24))),
          Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                  onPressed: () {
                    if (n == soal.length - 1) {
                      Navigator.pop(context);
                    } else {
                      setState(() {
                        n++;
                        picked = null;
                        options = mix();
                      });
                    }
                  },
                  child: Text(n == soal.length - 1 ? 'Selesai' : 'Lanjut'))),
        ],
      ]));
}

// emoji|nama|ucapan
const comic = ['🌧️|Narator|Hujan turun di kampus. Lab elektro tiba-tiba gelap.', '👩‍🔧|Sari|Raka, alat kita mati! Presentasinya satu jam lagi!', '🧑‍🎓|Raka|Tenang. Kita cek dari sumber dayanya dulu.', '🔦|Sari|Baterainya penuh. Sekringnya juga utuh.', '🐱|Kucing Lab|Meong. (duduk santai di atas kabel)', '🧑‍🎓|Raka|Lihat! Konektornya lepas gara-gara si Meong.', '💡|Narator|Klik. Lampu menyala, tepat sebelum dosen masuk.', '👩‍🔧|Sari|Besok kita rekrut dia jadi penguji ketahanan.'];
const novel = {
  'Bab 1: Surat di Perpustakaan': 'Nara menemukan secarik kertas terselip di buku rangkaian listrik yang sudah menguning. Tulisannya rapi: "Kalau kamu membaca ini, berarti kamu juga belum menyerah."\n\nIa hampir tertawa. Sore itu ia memang hampir menyerah. Nilai ujiannya jelek, dan laporan praktikum belum disentuh. Di bawah kalimat itu ada satu alamat: rak 7, buku bersampul hijau.',
  'Bab 2: Rak Tujuh': 'Buku hijau itu ternyata buku catatan. Halaman pertama berisi daftar kegagalan: tiga kali salah solder, dua kali proposal ditolak, satu kali menangis di tangga gedung.\n\nHalaman terakhir berbeda. "Semua itu terjadi sebelum alatku menyala." Nara membaca kalimat itu dua kali, lalu mengeluarkan pulpennya.',
  'Bab 3: Halaman Baru': 'Minggu demi minggu, Nara menulis di buku yang sama. Kesalahan, perbaikan, dan hal kecil yang berhasil.\n\nPada hari laporannya diterima, ia menyelipkan kertas baru ke buku rangkaian listrik. Seseorang, entah siapa, pasti akan membutuhkannya.',
};

class Library extends StatelessWidget {
  const Library({super.key});
  Widget book(BuildContext c, String icon, String title, List<Widget> pages) => panel(ListTile(
      leading: Text(icon, style: const TextStyle(fontSize: 32)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => Scaffold(
          backgroundColor: Theme.of(c).scaffoldBackgroundColor,
          appBar: AppBar(title: Text(title), actions: [
            IconButton(icon: const Icon(Icons.headphones), onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const Music())))
          ]),
          body: ListView(padding: const EdgeInsets.symmetric(vertical: 12), children: pages))))));

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Perpustakaan')),
      body: ListView(children: [
        head('Baca di Situs Resmi'),
        for (final (name, url) in const [
          ('WEBTOON Indonesia', 'https://www.webtoons.com/id/'),
          ('Komik Pendidikan', 'https://komik.pendidikan.id/online/'),
        ])
          panel(ListTile(
              leading: const Icon(Icons.menu_book, color: ungu, size: 32),
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication))),
        head('Komik'),
        book(context, '💡', 'Lab yang Gelap', [
          for (final p in comic)
            panel(Padding(padding: const EdgeInsets.all(18), child: Column(children: [
              Text(p.split('|')[0], style: const TextStyle(fontSize: 70)),
              Text(p.split('|')[1], style: const TextStyle(fontWeight: FontWeight.w900, color: ungu)),
              Text(p.split('|')[2], textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
            ]))),
        ]),
        head('Novel: Catatan Rak Tujuh'),
        for (final e in novel.entries)
          book(context, '📕', e.key, [
            Padding(padding: const EdgeInsets.all(24), child: Text(e.value, style: const TextStyle(fontFamily: 'serif', fontSize: 18, height: 1.8)))
          ]),
      ]));
}

class Music extends StatelessWidget {
  const Music({super.key});
  Future<void> play(String q) async {
    if (q.trim().isEmpty) return;
    await launchUrl(Uri.parse('https://open.spotify.com/search/${Uri.encodeComponent(q)}'),
        mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Musik Belajar')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
            textInputAction: TextInputAction.search,
            onSubmitted: play,
            decoration: const InputDecoration(labelText: 'Cari lagu atau penyanyi', prefixIcon: Icon(Icons.search), border: OutlineInputBorder())),
        for (final q in ['English songs for studying', 'Acoustic pop playlist', 'Lofi study beats', 'Piano focus music'])
          panel(ListTile(leading: const Icon(Icons.play_circle, color: ungu, size: 36), title: Text(q), onTap: () => play(q))),
      ]));
}
