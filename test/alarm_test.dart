import 'package:despertador_retro/models.dart';
import 'package:flutter_test/flutter_test.dart';

AlarmItem _alarm(int h, int m, List<int> days) => AlarmItem(
    id: 1, hour: h, minute: m, days: days, enabled: true, track: Track.padrao);

void main() {
  // 02/12/2026 é uma quarta-feira (weekday 3)
  final quarta10h = DateTime(2026, 12, 2, 10, 0);

  test('alarme de uma vez: hoje se ainda não passou', () {
    expect(_alarm(11, 30, []).nextFire(quarta10h), DateTime(2026, 12, 2, 11, 30));
  });

  test('alarme de uma vez: amanhã se já passou', () {
    expect(_alarm(7, 0, []).nextFire(quarta10h), DateTime(2026, 12, 3, 7, 0));
  });

  test('SEG–SEX pulando o fim de semana', () {
    final sexta8h = DateTime(2026, 12, 4, 8, 0);
    expect(_alarm(7, 0, [1, 2, 3, 4, 5]).nextFire(sexta8h), DateTime(2026, 12, 7, 7, 0));
  });

  test('só domingo', () {
    expect(_alarm(9, 30, [7]).nextFire(quarta10h), DateTime(2026, 12, 6, 9, 30));
  });

  test('rótulos dos dias', () {
    expect(_alarm(7, 0, [1, 2, 3, 4, 5]).daysLabel, 'SEG–SEX');
    expect(_alarm(7, 0, [6, 7]).daysLabel, 'SÁB–DOM');
    expect(_alarm(7, 0, [1, 2, 3, 4, 5, 6, 7]).daysLabel, 'TODO DIA');
    expect(_alarm(7, 0, []).daysLabel, 'UMA VEZ');
    expect(_alarm(7, 5, []).timeLabel, '07:05');
  });

  test('soneca: alarmes antigos ficam com 5 min, novos guardam a escolha', () {
    final antigo = AlarmItem.fromJson({
      'id': 1, 'hour': 7, 'minute': 0, 'days': [1], 'enabled': true,
      'track': Track.padrao.toJson(),
    });
    expect(antigo.snooze, 5);
    final novo = _alarm(7, 0, [1])..snooze = 10;
    expect(AlarmItem.fromJson(novo.toJson()).snooze, 10);
  });
}
