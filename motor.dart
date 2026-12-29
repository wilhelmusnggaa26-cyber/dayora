import 'dart:async';
import 'package:flutter/material.dart';
import 'main.dart';

/// Simulator kontrol motor 3 fasa: DOL dan star-delta.
class MotorLab extends StatefulWidget {
  const MotorLab({super.key});
  @override
  State<MotorLab> createState() => _MotorLabState();
}

class _MotorLabState extends State<MotorLab> with SingleTickerProviderStateMixin {
  late final spin = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  bool mcb = false, starDelta = false, run = false, delta = false, trip = false;
  Timer? timer;
  String log = 'Naikkan MCB, lalu tekan START.';

  void stop(String why) {
    timer?.cancel();
    spin.stop();
    setState(() {
      run = delta = false;
      log = why;
    });
  }

  void start() {
    if (!mcb) return setState(() => log = 'MCB masih OFF, tidak ada tegangan.');
    if (trip) return setState(() => log = 'TOR trip. Tekan RESET dulu.');
    if (run) return;
    spin.duration = Duration(milliseconds: starDelta ? 1200 : 500);
    spin.repeat();
    setState(() {
      run = true;
      delta = !starDelta;
      log = starDelta
          ? 'KM + KY aktif (bintang): arus dan torsi start sekitar 1/3 dari delta. Timer 5 detik.'
          : 'KM aktif (DOL): motor langsung mendapat tegangan penuh, arus start sekitar 5–7 kali nominal.';
    });
    if (starDelta) {
      timer = Timer(const Duration(seconds: 5), () {
        spin.duration = const Duration(milliseconds: 500);
        spin.repeat();
        setState(() {
          delta = true;
          log = 'Timer habis: KY lepas, lalu KD masuk (delta). KY dan KD di-interlock agar tidak hubung singkat.';
        });
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    spin.dispose();
    super.dispose();
  }

  Widget part(String name, bool on, [Color color = const Color(0xFF22C55E)]) => Container(
      width: 100,
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: on ? color : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(12),
          boxShadow: on ? [BoxShadow(color: color, blurRadius: 14)] : null),
      child: Text(name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)));

  Widget wires(bool on) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (final (n, c) in const [('R', Colors.red), ('S', Colors.amber), ('T', Colors.black)])
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(children: [
                Text(n, style: const TextStyle(fontSize: 11)),
                Container(width: 6, height: 22, color: on ? c : Colors.grey.shade300),
              ])),
      ]);

  Widget button(String text, Color color, VoidCallback f) => FilledButton(
      style: FilledButton.styleFrom(backgroundColor: color), onPressed: f, child: Text(text));

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Motor 3 Fasa')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('DOL')),
              ButtonSegment(value: true, label: Text('Star-Delta')),
            ],
            selected: {starDelta},
            onSelectionChanged: (v) {
              stop('Mode diganti. Tekan START.');
              setState(() => starDelta = v.first);
            }),
        SwitchListTile(
            title: const Text('MCB 3 fasa (380 V)'),
            value: mcb,
            onChanged: (v) {
              setState(() => mcb = v);
              if (!v) stop('MCB OFF, semua kontaktor lepas.');
            }),
        wires(mcb),
        Center(child: part('KM', run)),
        wires(run),
        Center(child: part('TOR', trip, Colors.redAccent)),
        wires(run),
        Center(child: RotationTransition(turns: spin, child: const Icon(Icons.settings, size: 110, color: ungu))),
        if (starDelta) Row(mainAxisAlignment: MainAxisAlignment.center, children: [part('KY Bintang', run && !delta), part('KD Delta', run && delta)]),
        const SizedBox(height: 10),
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          button('START', Colors.green, start),
          button('STOP', Colors.red, () => stop('STOP ditekan, rangkaian kontrol terputus.')),
          button('Beban lebih', Colors.orange, () {
            if (!run) return;
            trip = true;
            stop('Arus berlebih: TOR trip dan memutus kontrol untuk melindungi motor.');
          }),
          button('RESET', ungu, () => setState(() {
                trip = false;
                log = 'TOR sudah di-reset.';
              })),
        ]),
        panel(Padding(padding: const EdgeInsets.all(16), child: Text('💡 $log')), color: lilac),
      ]));
}
