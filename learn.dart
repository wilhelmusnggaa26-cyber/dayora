import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'data.dart';
import 'extra.dart';
import 'main.dart';
import 'notif.dart';

const _en = 'schedule=jadwal,deadline=tenggat,lecture=kuliah,assignment=tugas,meeting=rapat,library=perpustakaan,research=penelitian,internship=magang,circuit=rangkaian,voltage=tegangan,current=arus,resistance=hambatan,power=daya,improve=meningkatkan,achieve=mencapai,attend=menghadiri,submit=mengumpulkan,borrow=meminjam,lend=meminjamkan,explain=menjelaskan,understand=memahami,practice=berlatih,knowledge=pengetahuan,skill=keterampilan,goal=tujuan,effort=usaha,success=keberhasilan,failure=kegagalan,opportunity=kesempatan,challenge=tantangan,environment=lingkungan,waste=sampah,recycle=mendaur ulang,community=komunitas,leader=pemimpin,teamwork=kerja sama,decision=keputusan,advice=nasihat,question=pertanyaan,answer=jawaban,breakfast=sarapan,lunch=makan siang,dinner=makan malam,hungry=lapar,thirsty=haus,tired=lelah,busy=sibuk,ready=siap,early=awal,late=terlambat,always=selalu,sometimes=kadang-kadang,never=tidak pernah,expensive=mahal,cheap=murah,difficult=sulit,easy=mudah,important=penting,brave=berani,honest=jujur';
const _ja = 'あ=a,い=i,う=u,え=e,お=o,か=ka,き=ki,く=ku,け=ke,こ=ko,さ=sa,し=shi,す=su,せ=se,そ=so,た=ta,ち=chi,つ=tsu,て=te,と=to,な=na,に=ni,ぬ=nu,ね=ne,の=no,は=ha,ひ=hi,ふ=fu,へ=he,ほ=ho,ま=ma,み=mi,む=mu,め=me,も=mo,や=ya,ゆ=yu,よ=yo,ら=ra,り=ri,る=ru,れ=re,ろ=ro,わ=wa,を=wo,ん=n,ありがとう=terima kasih,おはよう=selamat pagi,こんにちは=selamat siang,こんばんは=selamat malam,さようなら=selamat tinggal,すみません=permisi,がくせい=mahasiswa,せんせい=guru,ともだち=teman,だいがく=universitas,べんきょう=belajar,みず=air,ごはん=nasi,ほん=buku,いえ=rumah,ねこ=kucing,いぬ=anjing';
// pertanyaan | arti | kata kunci jawaban
const _talk = ['What is your name?|Siapa namamu?|name,i am,i\'m', 'Where do you study?|Kuliah di mana?|study,university,at',
  'What is your major?|Apa jurusanmu?|engineering,major,study', 'How are you today?|Apa kabarmu?|fine,good,great,tired,ok',
  'What did you eat for breakfast?|Sarapan apa?|ate,had,rice,bread,egg,nothing', 'What time do you wake up?|Bangun jam berapa?|wake,at,o\'clock',
  'What do you like to do?|Suka melakukan apa?|like,love,enjoy', 'Why do you learn English?|Mengapa belajar Inggris?|because,to,want',
  'Where do you live?|Tinggal di mana?|live,in', 'What will you do tomorrow?|Besok mau apa?|will,going',
  'Who is your best friend?|Siapa sahabatmu?|friend,is,name', 'What is your favourite food?|Makanan favorit?|favorite,favourite,like,is',
  'What did you do yesterday?|Kemarin apa?|went,did,studied,was,had', 'Can you describe your campus?|Ceritakan kampusmu.|campus,is,has,there',
  'What is your dream job?|Pekerjaan impian?|want,dream,engineer,be', 'How do you go to campus?|Ke kampus naik apa?|by,walk,go,ride',
  'What do you do on weekends?|Akhir pekan apa?|usually,i,play,study,rest', 'Which gadget do you use the most?|Gawai apa?|phone,laptop,use'];

Map<String, String> _bank(String s) =>
    {for (final p in s.split(',')) p.split('=')[0]: p.split('=')[1]};

final _tts = FlutterTts();
final _stt = SpeechToText();

Future<void> say(String text, String lang) async {
  await _tts.setLanguage(lang);
  await _tts.setSpeechRate(0.4);
  await _tts.speak(text);
}

int totalXp(List<Item> items) =>
    items.where((i) => i.kind == 'quiz').fold(0, (a, i) => a + i.status * 10);

class LearnPage extends StatelessWidget {
  final List<Item> items;
  const LearnPage(this.items, {super.key});

  Widget card(BuildContext c, String icon, String title, String sub, Color color) => panel(
      ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: Text(icon, style: const TextStyle(fontSize: 40)),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
        subtitle: Text(sub, style: const TextStyle(color: Colors.white)),
        trailing: const Icon(Icons.play_circle_fill, color: Colors.white, size: 38),
        onTap: () {
          // Soal yang belum pernah muncul didahulukan.
          final seen = items.where((i) => i.kind == 'quiz').expand((i) => i.note.split('|')).toList();
          final keys = title == 'Percakapan'
              ? _talk.toList()
              : _bank(title == 'English' ? _en : _ja).keys.toList();
          keys.shuffle();
          keys.sort((a, b) => seen.lastIndexOf(a).compareTo(seen.lastIndexOf(b)));
          // Percakapan selalu dibuka dengan tiga pertanyaan perkenalan.
          final pick = title == 'Percakapan'
              ? [..._talk.take(3), ...keys.where((k) => !_talk.take(3).contains(k)).take(5)]
              : (keys.take(20).toList()..shuffle());
          Navigator.push(c, MaterialPageRoute(builder: (_) => Lesson(title, pick)));
        },
      ),
      color: color);

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 20), children: [
        header(context, 'Learn. Practice. Grow.',
            'Level ${1 + totalXp(items) ~/ 200} • ${totalXp(items)} XP', '🦉'),
        const SizedBox(height: 10),
        explore(context),
        card(context, '🇬🇧', 'English', 'Pilih arti, dengarkan, ucapkan', ungu),
        card(context, '🇯🇵', 'Japanese', 'Hiragana dan kosakata', const Color(0xFFD9577F)),
        card(context, '🗣️', 'Percakapan', 'Tanya jawab dengan suara', teal),
      ]);
}

class Lesson extends StatefulWidget {
  final String course;
  final List<String> keys;
  const Lesson(this.course, this.keys, {super.key});
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  int n = -1, score = 0; // -1 = halaman penjelasan
  bool? correct;
  String heard = '';
  List<String> options = [];
  final input = TextEditingController();

  bool get talk => widget.course == 'Percakapan';
  String get lang => widget.course == 'Japanese' ? 'ja-JP' : 'en-US';
  Map<String, String> get bank => _bank(widget.course == 'English' ? _en : _ja);
  String get key => widget.keys[n];
  String get prompt => talk ? key.split('|')[0] : key;
  // 0 pilih arti, 1 dengarkan, 2 ucapkan
  int get type => talk ? 2 : (key.length == 1 ? n % 2 : n % 3);

  void next() {
    if (n == widget.keys.length - 1) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      n++;
      correct = null;
      heard = '';
      input.clear();
      if (!talk) {
        final wrong = bank.values.where((v) => v != bank[key]).toList()..shuffle();
        options = [bank[key]!, ...wrong.take(3)]..shuffle();
      }
    });
    if (type != 0) say(prompt, lang);
  }

  Future<void> answer(bool ok) async {
    setState(() {
      correct = ok;
      if (ok) score++;
    });
    if (n == widget.keys.length - 1) {
      await Store.save(Item(kind: 'quiz', category: widget.course, at: DateTime.now(),
          status: score, priority: widget.keys.length, note: widget.keys.join('|')));
      Notif.changed.value++;
    }
  }

  void check(String text) {
    if (correct != null || text.trim().isEmpty) return;
    final t = text.toLowerCase();
    setState(() => heard = text);
    answer(talk
        ? key.split('|')[2].split(',').any((w) => RegExp('\\b${RegExp.escape(w)}\\b').hasMatch(t))
        : t.replaceAll(' ', '').contains(key.toLowerCase()));
  }

  Future<void> listen() async {
    if (!await _stt.initialize()) {
      if (mounted) setState(() => heard = 'Mikrofon tidak tersedia, ketik jawabanmu.');
      return;
    }
    await _stt.listen(
        localeId: lang.replaceAll('-', '_'),
        onResult: (r) {
          if (!mounted) return;
          setState(() => heard = r.recognizedWords);
          if (r.finalResult) check(r.recognizedWords);
        });
  }

  Widget intro() => Column(children: [
        const Text('📘', style: TextStyle(fontSize: 70)),
        Text(
            talk
                ? 'Hai, saya Wilhelmus. Sebelum ke tahap pembelajaran, alangkah baiknya kita kenalan terlebih dahulu. Dengarkan pertanyaan saya, lalu jawab dengan kalimat Inggris. Contoh: "My name is Whily." Gunakan "I ..." untuk dirimu dan "because ..." untuk memberi alasan.'
                : widget.course == 'English'
                    ? 'Kamu akan memilih arti kata, mendengarkan, dan mengucapkannya. Dengarkan dulu, tirukan, lalu ingat artinya. Contoh: "I have a meeting" = saya ada rapat.'
                    : 'Hiragana adalah huruf dasar Jepang. Tiap huruf mewakili satu bunyi: あ a, い i, う u, え e, お o. Vokal dibaca seperti dalam bahasa Indonesia.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, height: 1.5)),
        const SizedBox(height: 24),
        if (talk)
          TextButton.icon(
              onPressed: () => say('Hai, saya Wilhelmus. Sebelum ke tahap pembelajaran, alangkah baiknya kita kenalan terlebih dahulu.', 'id-ID'),
              icon: const Icon(Icons.volume_up),
              label: const Text('Dengarkan Wilhelmus')),
        FilledButton(onPressed: next, child: const Text('Mulai Latihan')),
      ]);

  Widget question() => Column(children: [
        LinearProgressIndicator(value: (n + 1) / widget.keys.length, minHeight: 12),
        const SizedBox(height: 24),
        Text(['Apa artinya?', 'Dengarkan, lalu pilih artinya', talk ? 'Jawab pertanyaan ini' : 'Ucapkan kata ini'][type]),
        const SizedBox(height: 12),
        if (type != 1 || correct != null)
          Text(prompt, textAlign: TextAlign.center,
              style: TextStyle(fontSize: talk ? 24 : 46, fontWeight: FontWeight.w900, color: navy)),
        if (talk) Text(key.split('|')[1]),
        IconButton.filledTonal(iconSize: 36, onPressed: () => say(prompt, lang), icon: const Icon(Icons.volume_up)),
        const SizedBox(height: 16),
        if (type != 2)
          for (final o in options)
            panel(
                ListTile(
                    title: Text(o, textAlign: TextAlign.center),
                    onTap: () {
                      if (correct == null) answer(o == bank[key]);
                    }),
                color: correct != null && o == bank[key] ? mint : Colors.white)
        else ...[
          FilledButton.icon(onPressed: correct == null ? listen : null, icon: const Icon(Icons.mic), label: const Text('Bicara')),
          TextField(controller: input, onSubmitted: check, decoration: const InputDecoration(labelText: 'atau ketik jawaban')),
          if (heard.isNotEmpty) Text('Terdengar: $heard'),
          if (correct == null) TextButton(onPressed: () => answer(false), child: const Text('Lewati')),
        ],
        if (correct != null) ...[
          const SizedBox(height: 12),
          Text(correct! ? 'Benar! 🎉' : talk ? 'Coba gunakan kata: ${key.split('|')[2]}' : 'Jawaban: $key = ${bank[key]}',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          if (n == widget.keys.length - 1)
            Text('🏆 +${score * 10} XP', style: const TextStyle(fontSize: 28)),
          FilledButton(onPressed: next, child: Text(n == widget.keys.length - 1 ? 'Selesai' : 'Lanjut')),
        ],
      ]);

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(widget.course)),
      body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: n < 0 ? intro() : question()));
}
