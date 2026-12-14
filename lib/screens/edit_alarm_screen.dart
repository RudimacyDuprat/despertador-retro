import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import 'music_screen.dart';

/// Criar ou editar um alarme.
class EditAlarmScreen extends StatefulWidget {
  const EditAlarmScreen({super.key, this.existing});

  final AlarmItem? existing;

  @override
  State<EditAlarmScreen> createState() => _EditAlarmScreenState();
}

class _EditAlarmScreenState extends State<EditAlarmScreen> {
  late int _hour;
  late int _minute;
  late Set<int> _days;
  late Track _track;
  late int _snooze;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final now = DateTime.now();
    _hour = e?.hour ?? 7;
    _minute = e?.minute ?? 0;
    if (e == null && now.hour >= 7) {
      _hour = now.hour;
      _minute = now.minute;
    }
    _days = {...?e?.days};
    if (e == null) _days = {1, 2, 3, 4, 5};
    _track = e?.track ?? store.tracks.last;
    _snooze = e?.snooze ?? snoozePadrao;
  }

  void _addHour(int d) => setState(() => _hour = (_hour + d) % 24);
  void _addMinute(int d) => setState(() => _minute = (_minute + d) % 60);

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t != null) {
      setState(() {
        _hour = t.hour;
        _minute = t.minute;
      });
    }
  }

  Future<void> _pickTrack() async {
    final t = await Navigator.of(context).push<Track>(MaterialPageRoute(
        builder: (_) => MusicScreen(pickMode: true, selectedPath: _track.path)));
    if (t != null) setState(() => _track = t);
  }

  Future<void> _save() async {
    final item = await store.saveAlarm(
      existing: widget.existing,
      hour: _hour,
      minute: _minute,
      days: _days.toList()..sort(),
      track: _track,
      snooze: _snooze,
    );
    if (!mounted) return;
    final now = DateTime.now();
    final mins = (item.nextFire(now).difference(now).inSeconds / 60).ceil();
    final h = mins ~/ 60;
    final m = mins % 60;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(h > 0
            ? 'Alarme salvo! Toca em ${h}h ${m}min.'
            : 'Alarme salvo! Toca em $m min.')));
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    await store.delete(widget.existing!);
    if (mounted) Navigator.pop(context);
  }

  Widget _stepper(String value, String nome, void Function(int) add) {
    Widget arrow(String s, int d, String label) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            onTap: () => add(d),
            child: Container(
              width: 64,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: Retro.panelHi, border: Border.all(color: Retro.line, width: 3)),
              child: Text(s, style: Retro.pixel(12, Retro.green)),
            ),
          ),
        );
    return Column(
      children: [
        arrow('▲', 1, 'Aumentar $nome'),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickTime,
          child: Text(value,
              style: Retro.pixel(46, Retro.green).copyWith(shadows: const [
                Shadow(color: Retro.greenDark, offset: Offset(4, 4))
              ])),
        ),
        const SizedBox(height: 8),
        arrow('▼', -1, 'Diminuir $nome'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Voltar',
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: Retro.panelHi,
                          border: Border.all(color: Retro.line, width: 3)),
                      child: Text('<', style: Retro.pixel(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Text(editing ? 'EDITAR ALARME' : 'NOVO ALARME',
                    style: Retro.pixel(14, Retro.yellow)),
              ],
            ),
            const SizedBox(height: 20),
            PixelBox(
              color: Retro.screen,
              border: Retro.green,
              borderWidth: 4,
              shadow: true,
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _stepper(doisDigitos(_hour), 'hora', _addHour),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(':', style: Retro.pixel(40, Retro.green)),
                      ),
                      _stepper(doisDigitos(_minute), 'minuto', _addMinute),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('toque no número para digitar',
                      style: Retro.body(18, Retro.dim)),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('REPETIR', style: Retro.pixel(11)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var d = 1; d <= 7; d++) ...[
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: _days.contains(d),
                      label: diasCurtos[d - 1],
                      child: GestureDetector(
                        onTap: () => setState(() =>
                            _days.contains(d) ? _days.remove(d) : _days.add(d)),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _days.contains(d) ? Retro.yellow : Retro.panel,
                            border: Border.all(
                                color: _days.contains(d) ? Colors.black : Retro.line,
                                width: 3),
                          ),
                          child: Text(diasCurtos[d - 1].substring(0, 1),
                              style: Retro.pixel(
                                  11, _days.contains(d) ? Retro.screen : Retro.muted)),
                        ),
                      ),
                    ),
                  ),
                  if (d < 7) const SizedBox(width: 6),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(_days.isEmpty ? 'Nenhum dia: toca uma vez só.' : '',
                style: Retro.body(18, Retro.dim)),
            const SizedBox(height: 14),
            Text('MÚSICA', style: Retro.pixel(11)),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickTrack,
              child: PixelBox(
                color: Retro.panelHi,
                border: Retro.pink,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Text('♪', style: Retro.pixel(16, Retro.pink)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(_track.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Retro.body(24)),
                    ),
                    Text('TROCAR', style: Retro.pixel(9, Retro.pink)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text('SONECA', style: Retro.pixel(11)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final m in opcoesSoneca) ...[
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: _snooze == m,
                      label: 'Soneca de $m minutos',
                      child: GestureDetector(
                        onTap: () => setState(() => _snooze = m),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _snooze == m ? Retro.blue : Retro.panel,
                            border: Border.all(
                                color: _snooze == m ? Colors.black : Retro.line,
                                width: 3),
                          ),
                          child: Text('$m MIN',
                              style: Retro.pixel(
                                  10, _snooze == m ? Retro.screen : Retro.muted)),
                        ),
                      ),
                    ),
                  ),
                  if (m != opcoesSoneca.last) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 28),
            PixelButton(label: 'SALVAR ▶', fontSize: 12, onTap: _save),
            if (editing) ...[
              const SizedBox(height: 14),
              PixelButton(
                  label: 'APAGAR ALARME', dashed: true, color: Retro.pink, onTap: _delete),
            ],
          ],
        ),
      ),
    );
  }
}
