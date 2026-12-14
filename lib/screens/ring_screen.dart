import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:alarm/utils/alarm_set.dart';
import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/pixel_art.dart';

/// Tela que aparece quando o alarme toca.
/// Aperte A 5 vezes para desligar, ou B para soneca.
class RingScreen extends StatefulWidget {
  const RingScreen({super.key, required this.settings});

  final AlarmSettings settings;

  @override
  State<RingScreen> createState() => _RingScreenState();
}

class _RingScreenState extends State<RingScreen>
    with SingleTickerProviderStateMixin {
  static const _hitsToStop = 5;
  int _hits = 0;
  bool _done = false;
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  StreamSubscription<AlarmSet>? _ringingSub;

  @override
  void initState() {
    super.initState();
    // Se o alarme for desligado pela notificação, fecha esta tela também.
    _ringingSub = Alarm.ringing.listen((set) {
      final stillRinging = set.alarms.any((a) => a.id == widget.settings.id);
      if (!stillRinging && !_done && mounted) {
        _done = true;
        store.finish(widget.settings.id);
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _ringingSub?.cancel();
    _blink.dispose();
    super.dispose();
  }

  Future<void> _pressA() async {
    if (_done) return;
    setState(() => _hits++);
    if (_hits >= _hitsToStop) {
      setState(() => _done = true);
      await store.finish(widget.settings.id);
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _pressB() async {
    if (_done) return;
    _done = true;
    final minutos = store.byId(widget.settings.id)?.snooze ?? snoozePadrao;
    await store.snooze(widget.settings.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Soneca! Toco de novo em $minutos min.')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final item = store.byId(widget.settings.id);
    final soneca = item?.snooze ?? snoozePadrao;
    final t = widget.settings.dateTime;
    final hora = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    return PopScope(
      canPop: false, // não sai sem desligar ou soneca
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 32, 22, 24),
            child: Column(
              children: [
                Text(t.hour < 12 ? 'STAGE 1 · MANHÃ' : 'STAGE 2 · TARDE',
                    style: Retro.pixel(11, Retro.muted)),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _done
                      ? const AlwaysStoppedAnimation<double>(1.0)
                      : Tween(begin: 0.35, end: 1.0).animate(_blink),
                  child: Text(
                    _done ? 'STAGE\nCLEAR!' : 'WAKE UP!',
                    textAlign: TextAlign.center,
                    style: Retro.pixel(30, _done ? Retro.green : Retro.yellow).copyWith(
                      height: 1.3,
                      shadows: const [Shadow(color: Retro.brick, offset: Offset(4, 4))],
                    ),
                  ),
                ),
                const Spacer(),
                PixelSun(size: MediaQuery.sizeOf(context).height < 700 ? 110 : 176),
                const Spacer(),
                Text(hora,
                    style: Retro.pixel(44, Retro.green).copyWith(shadows: const [
                      Shadow(color: Retro.greenDark, offset: Offset(4, 4))
                    ])),
                const SizedBox(height: 6),
                Text('♪ ${item?.track.name ?? 'Bipe 8-bit'} · em loop',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Retro.body(22, Retro.muted)),
                const SizedBox(height: 18),
                PixelBox(
                  color: Retro.screen,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text('APERTE A ${_hitsToStop}X PARA DESLIGAR',
                          textAlign: TextAlign.center, style: Retro.pixel(9)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _hitsToStop; i++)
                            Container(
                              width: 30,
                              height: 14,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: i < _hits ? Retro.green : Retro.panelHi,
                                border: Border.all(color: Colors.black, width: 2),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      children: [
                        RoundButton(
                            label: 'B',
                            semantic: 'Soneca de $soneca minutos',
                            color: Retro.blue,
                            size: 76,
                            onTap: _pressB),
                        const SizedBox(height: 10),
                        Text('SONECA +$soneca', style: Retro.pixel(9, Retro.blue)),
                      ],
                    ),
                    const SizedBox(width: 36),
                    Column(
                      children: [
                        RoundButton(
                            label: 'A',
                            semantic: 'Botão A, desligar alarme',
                            color: Retro.pink,
                            size: 104,
                            onTap: _pressA),
                        const SizedBox(height: 10),
                        Text('DESLIGAR', style: Retro.pixel(9, Retro.pink)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
