import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';

/// "SOUND TEST": ouvir, adicionar e escolher músicas.
/// Com [pickMode] = true, o botão de baixo devolve a música escolhida.
class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key, this.pickMode = false, this.selectedPath});

  final bool pickMode;
  final String? selectedPath;

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  final _player = AudioPlayer();
  final _rnd = Random();
  Timer? _eqTimer;
  List<double> _bars = List.filled(16, 8);
  String? _selected;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedPath ?? store.tracks.first.path;
    _player.setReleaseMode(ReleaseMode.loop);
  }

  @override
  void dispose() {
    _eqTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  Track get _current => store.tracks.firstWhere((t) => t.path == _selected,
      orElse: () => store.tracks.first);

  Future<void> _play(Track t) async {
    setState(() {
      _selected = t.path;
      _playing = true;
    });
    await _player.stop();
    if (t.isAsset) {
      // AssetSource já começa em "assets/"
      await _player.play(AssetSource(t.path.replaceFirst('assets/', '')));
    } else {
      await _player.play(DeviceFileSource(store.absolutePath(t)));
    }
    _eqTimer?.cancel();
    _eqTimer = Timer.periodic(const Duration(milliseconds: 140), (_) {
      if (!mounted) return;
      setState(() => _bars = List.generate(16, (_) => 6 + _rnd.nextDouble() * 30));
    });
  }

  Future<void> _stop() async {
    await _player.stop();
    _eqTimer?.cancel();
    setState(() {
      _playing = false;
      _bars = List.filled(16, 8);
    });
  }

  Future<void> _add() async {
    try {
      final t = await store.addTrackFromPhone();
      if (t != null) await _play(t);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não consegui abrir essa música. Tente MP3, WAV ou OGG.')));
    }
  }

  Future<void> _confirmRemove(Track t) async {
    if (t.isAsset) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Retro.panelHi,
        title: Text('REMOVER?', style: Retro.pixel(12, Retro.pink)),
        content: Text('Tirar "${t.name}" da playlist?', style: Retro.body(22)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('NÃO', style: Retro.pixel(10, Retro.muted))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('SIM', style: Retro.pixel(10, Retro.pink))),
        ],
      ),
    );
    if (ok == true) {
      if (_selected == t.path) {
        await _stop();
        _selected = Track.padrao.path;
      }
      await store.removeTrack(t);
    }
  }

  @override
  Widget build(BuildContext context) {
    const barColors = [Retro.pink, Retro.yellow, Retro.green];
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    Text('SOUND TEST', style: Retro.pixel(14, Retro.yellow)),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Coloque aqui suas trilhas de jogos antigos.',
                    style: Retro.body(22, Retro.muted)),
                const SizedBox(height: 14),
                PixelBox(
                  color: Retro.screen,
                  border: Retro.pink,
                  borderWidth: 4,
                  shadow: true,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_playing ? 'TOCANDO AGORA' : 'SELECIONADA',
                          style: Retro.pixel(9, Retro.pink)),
                      const SizedBox(height: 8),
                      Text(_current.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Retro.pixel(12)),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 36,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < _bars.length; i++) ...[
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                width: 14,
                                height: _bars[i],
                                color: barColors[i % 3],
                              ),
                              const SizedBox(width: 4),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: PixelButton(
                              label: _playing ? '■ PARAR' : '▶ OUVIR',
                              height: 44,
                              fontSize: 10,
                              color: _playing ? Retro.yellow : Retro.green,
                              onTap: () => _playing ? _stop() : _play(_current),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('SUA PLAYLIST', style: Retro.pixel(11)),
                    Text('segure p/ remover', style: Retro.body(18, Retro.dim)),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: store.tracks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final t = store.tracks[i];
                      final on = t.path == _selected;
                      return GestureDetector(
                        onTap: () => _play(t),
                        onLongPress: () => _confirmRemove(t),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: on ? Retro.panelHi : Retro.panel,
                            border: Border.all(
                                color: on ? Retro.green : Retro.line, width: 3),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 26,
                                child: Text(on ? '▶' : '${i + 1}',
                                    style: Retro.pixel(10, on ? Retro.green : Retro.line)),
                              ),
                              Expanded(
                                child: Text(t.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Retro.body(22)),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                PixelButton(label: '+ ADICIONAR MÚSICA', dashed: true, onTap: _add),
                const SizedBox(height: 6),
                Text('MP3, WAV ou OGG · do seu celular',
                    textAlign: TextAlign.center, style: Retro.body(18, Retro.dim)),
                const SizedBox(height: 10),
                PixelButton(
                  label: widget.pickMode ? 'USAR ESTA ▶' : 'PRONTO',
                  fontSize: 12,
                  onTap: () async {
                    await _stop();
                    if (!context.mounted) return;
                    Navigator.pop(context, widget.pickMode ? _current : null);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
