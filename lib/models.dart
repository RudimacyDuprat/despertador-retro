/// Uma música da playlist (o bipe padrão ou um arquivo seu).
class Track {
  const Track({required this.name, required this.path, required this.isAsset});

  final String name;
  final String path; // asset ("assets/audio/...") ou caminho do arquivo no celular
  final bool isAsset;

  static const padrao = Track(
    name: 'Bipe 8-bit (padrão)',
    path: 'assets/audio/bipe_8bit.wav',
    isAsset: true,
  );

  Map<String, dynamic> toJson() => {'name': name, 'path': path, 'isAsset': isAsset};

  factory Track.fromJson(Map<String, dynamic> j) => Track(
        name: j['name'] as String,
        path: j['path'] as String,
        isAsset: j['isAsset'] as bool? ?? false,
      );
}

const diasCurtos = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB', 'DOM'];
const mesesCurtos = [
  'JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN',
  'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ'
];

String doisDigitos(int n) => n.toString().padLeft(2, '0');

/// Um alarme salvo.
class AlarmItem {
  AlarmItem({
    required this.id,
    required this.hour,
    required this.minute,
    required this.days,
    required this.enabled,
    required this.track,
    this.snooze = 5,
  });

  final int id;
  int hour;
  int minute;
  List<int> days; // 1 = segunda ... 7 = domingo. Vazio = toca uma vez só.
  bool enabled;
  Track track;
  int snooze; // minutos de soneca (5, 10, 15 ou 20)

  String get timeLabel => '${doisDigitos(hour)}:${doisDigitos(minute)}';

  String get daysLabel {
    final d = days.toSet();
    if (d.isEmpty) return 'UMA VEZ';
    if (d.length == 7) return 'TODO DIA';
    if (d.length == 5 && d.containsAll([1, 2, 3, 4, 5])) return 'SEG–SEX';
    if (d.length == 2 && d.containsAll([6, 7])) return 'SÁB–DOM';
    final sorted = d.toList()..sort();
    return sorted.map((x) => diasCurtos[x - 1]).join(' ');
  }

  /// Próxima vez que este alarme deve tocar depois de [now].
  DateTime nextFire(DateTime now) {
    for (var offset = 0; offset <= 7; offset++) {
      final c = DateTime(now.year, now.month, now.day + offset, hour, minute);
      if (!c.isAfter(now)) continue;
      if (days.isEmpty || days.contains(c.weekday)) return c;
    }
    return DateTime(now.year, now.month, now.day + 1, hour, minute);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'days': days,
        'enabled': enabled,
        'track': track.toJson(),
        'snooze': snooze,
      };

  factory AlarmItem.fromJson(Map<String, dynamic> j) => AlarmItem(
        id: j['id'] as int,
        hour: j['hour'] as int,
        minute: j['minute'] as int,
        days: (j['days'] as List).map((e) => e as int).toList(),
        enabled: j['enabled'] as bool,
        track: Track.fromJson(Map<String, dynamic>.from(j['track'] as Map)),
        snooze: j['snooze'] as int? ?? 5, // alarmes antigos ficam com 5 min
      );
}
