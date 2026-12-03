import 'dart:async';

import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/pixel_art.dart';
import 'edit_alarm_screen.dart';
import 'music_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _faltam(DateTime alvo) {
    final d = alvo.difference(_now);
    final min = (d.inSeconds / 60).ceil();
    if (min < 60) return 'em $min min';
    final h = min ~/ 60;
    final m = min % 60;
    if (h < 24) return 'em ${h}h ${doisDigitos(m)}min';
    return 'em ${h ~/ 24}d ${h % 24}h';
  }

  void _abrirEditor([AlarmItem? item]) {
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EditAlarmScreen(existing: item)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final next = store.nextAlarm(_now);
            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('1UP', style: Retro.pixel(11, Retro.yellow)),
                      Text('HI-SCORE ${next?.$1.timeLabel ?? '--:--'}',
                          style: Retro.pixel(11)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  PixelBox(
                    color: Retro.screen,
                    border: Retro.green,
                    borderWidth: 4,
                    shadow: true,
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
                    child: Column(
                      children: [
                        Text('AGORA', style: Retro.pixel(10, Retro.muted)),
                        const SizedBox(height: 8),
                        FittedBox(
                          child: Text(
                            '${doisDigitos(_now.hour)}:${doisDigitos(_now.minute)}',
                            style: Retro.pixel(52, Retro.green).copyWith(
                              shadows: const [
                                Shadow(color: Retro.greenDark, offset: Offset(4, 4))
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${_diaSemana(_now)} · ${doisDigitos(_now.day)} ${mesesCurtos[_now.month - 1]}',
                          style: Retro.body(22, Retro.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  PixelBox(
                    color: Retro.panelHi,
                    border: Retro.yellow,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        const PixelBell(size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('PRÓXIMO ALARME', style: Retro.pixel(10, Retro.yellow)),
                              Text(
                                next == null
                                    ? 'nenhum alarme ligado'
                                    : '${_faltam(next.$2)} · ${next.$1.timeLabel}',
                                style: Retro.body(24),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('SELECT ALARME', style: Retro.pixel(12)),
                      Text('${store.alarms.length} salvos',
                          style: Retro.body(20, Retro.muted)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: store.alarms.isEmpty
                        ? Center(
                            child: Text(
                              'Nenhum alarme ainda.\nAperte + NOVO para começar!',
                              textAlign: TextAlign.center,
                              style: Retro.body(22, Retro.muted),
                            ),
                          )
                        : ListView.separated(
                            itemCount: store.alarms.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, i) =>
                                _AlarmTile(item: store.alarms[i], onEdit: _abrirEditor),
                          ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: PixelButton(
                          label: '♪ MÚSICAS',
                          color: Retro.pink,
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => const MusicScreen())),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PixelButton(label: '+ NOVO', onTap: () => _abrirEditor()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('INSERT COIN TO SNOOZE',
                      textAlign: TextAlign.center, style: Retro.pixel(9, Retro.dim)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _diaSemana(DateTime d) {
    const nomes = ['SEGUNDA', 'TERÇA', 'QUARTA', 'QUINTA', 'SEXTA', 'SÁBADO', 'DOMINGO'];
    return nomes[d.weekday - 1];
  }
}

class _AlarmTile extends StatelessWidget {
  const _AlarmTile({required this.item, required this.onEdit});

  final AlarmItem item;
  final void Function(AlarmItem) onEdit;

  @override
  Widget build(BuildContext context) {
    final on = item.enabled;
    return GestureDetector(
      onTap: () => onEdit(item),
      child: PixelBox(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.timeLabel, style: Retro.pixel(18, on ? Retro.text : Retro.dim)),
                  const SizedBox(height: 2),
                  Text(
                    '${item.daysLabel} · ♪ ${item.track.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Retro.body(19, Retro.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 64,
              child: PixelButton(
                label: on ? 'ON' : 'OFF',
                height: 44,
                fontSize: 10,
                color: on ? Retro.green : Retro.dim,
                onTap: () => store.toggle(item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
