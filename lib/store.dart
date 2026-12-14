import 'dart:convert';
import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Ids de soneca = 10000 + id do alarme.
const snoozeBase = 10000;
const snoozePadrao = 5;
const opcoesSoneca = [5, 10, 15, 20];

/// Guarda os alarmes e a playlist, e agenda tudo no sistema.
class Store extends ChangeNotifier {
  final List<AlarmItem> alarms = [];
  final List<Track> tracks = [Track.padrao];

  /// Pasta "Documents" do app. As músicas ficam em `<docsDir>/musicas/`
  /// e são salvas com caminho RELATIVO (o pacote de alarme exige assim).
  String docsDir = '';

  /// Caminho completo de uma música (para tocar na pré-escuta).
  String absolutePath(Track t) => t.isAsset ? t.path : '$docsDir/${t.path}';

  static const _kAlarms = 'alarms_v1';
  static const _kTracks = 'tracks_v1';

  Future<void> load() async {
    docsDir = (await getApplicationDocumentsDirectory()).path;
    final prefs = await SharedPreferences.getInstance();
    final a = prefs.getString(_kAlarms);
    final t = prefs.getString(_kTracks);
    if (a != null) {
      alarms
        ..clear()
        ..addAll((jsonDecode(a) as List)
            .map((e) => AlarmItem.fromJson(Map<String, dynamic>.from(e as Map))));
    }
    if (t != null) {
      tracks
        ..clear()
        ..add(Track.padrao)
        ..addAll((jsonDecode(t) as List)
            .map((e) => Track.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((x) => !x.isAsset && File(absolutePath(x)).existsSync()));
    }
    _sortAlarms();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAlarms, jsonEncode(alarms.map((e) => e.toJson()).toList()));
    await prefs.setString(_kTracks,
        jsonEncode(tracks.where((x) => !x.isAsset).map((e) => e.toJson()).toList()));
  }

  void _sortAlarms() =>
      alarms.sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));

  int get _nextId =>
      alarms.isEmpty ? 1 : alarms.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;

  AlarmItem? byId(int id) {
    final base = id >= snoozeBase ? id - snoozeBase : id;
    for (final a in alarms) {
      if (a.id == base) return a;
    }
    return null;
  }

  /// O próximo alarme ligado (para a tela inicial).
  (AlarmItem, DateTime)? nextAlarm(DateTime now) {
    (AlarmItem, DateTime)? best;
    for (final a in alarms.where((e) => e.enabled)) {
      final t = a.nextFire(now);
      if (best == null || t.isBefore(best.$2)) best = (a, t);
    }
    return best;
  }

  // ---------- Alarmes ----------

  Future<AlarmItem> saveAlarm({
    AlarmItem? existing,
    required int hour,
    required int minute,
    required List<int> days,
    required Track track,
    required int snooze,
  }) async {
    final item = existing ??
        AlarmItem(id: _nextId, hour: hour, minute: minute, days: days, enabled: true, track: track);
    item
      ..hour = hour
      ..minute = minute
      ..days = days
      ..track = track
      ..snooze = snooze
      ..enabled = true;
    if (existing == null) alarms.add(item);
    _sortAlarms();
    await _schedule(item);
    await _save();
    notifyListeners();
    return item;
  }

  Future<void> toggle(AlarmItem item) async {
    item.enabled = !item.enabled;
    await _schedule(item);
    await _save();
    notifyListeners();
  }

  Future<void> delete(AlarmItem item) async {
    alarms.remove(item);
    await Alarm.stop(item.id);
    await Alarm.stop(snoozeBase + item.id);
    await _save();
    notifyListeners();
  }

  /// Agenda (ou cancela) um alarme no sistema.
  Future<void> _schedule(AlarmItem item, {DateTime? after}) async {
    if (!item.enabled) {
      await Alarm.stop(item.id);
      return;
    }
    final when = item.nextFire(after ?? DateTime.now());
    await Alarm.set(alarmSettings: buildSettings(item.id, when, item));
  }

  /// Ao abrir o app, garante que todos os alarmes ligados estão agendados.
  Future<void> rescheduleAll() async {
    for (final a in alarms) {
      if (await Alarm.isRinging(a.id)) continue;
      await _schedule(a);
    }
  }

  AlarmSettings buildSettings(int id, DateTime when, AlarmItem item) {
    return AlarmSettings(
      id: id,
      dateTime: when,
      assetAudioPath: item.track.path,
      loopAudio: true,
      vibrate: true,
      // volume sobe aos poucos em 3s, até o volume do celular
      volumeSettings: VolumeSettings.fade(fadeDuration: const Duration(seconds: 3)),
      warningNotificationOnKill: Platform.isIOS,
      androidFullScreenIntent: true,
      notificationSettings: NotificationSettings(
        title: 'WAKE UP! ${item.timeLabel}',
        body: '♪ ${item.track.name}',
        stopButton: 'DESLIGAR',
      ),
    );
  }

  /// Chamado quando o alarme foi desligado na tela "tocando".
  Future<void> finish(int ringingId) async {
    await Alarm.stop(ringingId);
    final item = byId(ringingId);
    if (item == null) return;
    if (item.days.isEmpty) {
      item.enabled = false; // alarme de uma vez só
      await Alarm.stop(item.id);
    } else if (ringingId == item.id) {
      // agenda a próxima repetição (a partir de 1 min depois, para não repetir hoje)
      await _schedule(item, after: DateTime.now().add(const Duration(minutes: 1)));
    }
    await _save();
    notifyListeners();
  }

  /// Soneca: para agora e toca de novo depois dos minutos escolhidos no alarme.
  Future<void> snooze(int ringingId) async {
    await Alarm.stop(ringingId);
    final item = byId(ringingId);
    if (item == null) return;
    final when = DateTime.now().add(Duration(minutes: item.snooze));
    await Alarm.set(alarmSettings: buildSettings(snoozeBase + item.id, when, item));
    if (ringingId == item.id && item.days.isNotEmpty) {
      await _schedule(item, after: DateTime.now().add(const Duration(minutes: 1)));
    }
  }

  // ---------- Músicas ----------

  /// Abre o seletor de arquivos e copia a música para a pasta do app.
  Future<Track?> addTrackFromPhone() async {
    final picked = await FilePicker.pickFile(type: FileType.audio);
    if (picked == null) return null;

    final folder = Directory('$docsDir/musicas');
    if (!folder.existsSync()) folder.createSync(recursive: true);
    final safeName = picked.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final relative = 'musicas/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final dest = File('$docsDir/$relative');
    final source = picked.path;
    if (source != null) {
      await File(source).copy(dest.path);
    } else {
      // Alguns celulares não dão o caminho do arquivo: copia pelos bytes.
      await dest.writeAsBytes(await picked.readAsBytes());
    }

    final dot = picked.name.lastIndexOf('.');
    final title = dot > 0 ? picked.name.substring(0, dot) : picked.name;
    final track = Track(name: title, path: relative, isAsset: false);
    tracks.add(track);
    await _save();
    notifyListeners();
    return track;
  }

  Future<void> removeTrack(Track t) async {
    if (t.isAsset) return;
    tracks.removeWhere((x) => x.path == t.path);
    // alarmes que usavam essa música voltam para o bipe padrão
    for (final a in alarms.where((a) => a.track.path == t.path)) {
      a.track = Track.padrao;
      await _schedule(a);
    }
    try {
      File(absolutePath(t)).deleteSync();
    } catch (_) {}
    await _save();
    notifyListeners();
  }
}

final store = Store();
