import 'contracts.dart';
import 'decimal.dart';

class Parameters {
  final Json data;
  Parameters(this.data) {
    if (data['version'] == null || data['parameters'] is! List)
      invalid('Paquete de parámetros inválido');
  }
  Json get(String id, DateTime at) {
    final list = (data['parameters'] as List)
        .cast<Json>()
        .where((p) =>
            p['id'] == id &&
            !at.isBefore(date(p['from'])) &&
            !at.isAfter(date(p['to'])))
        .toList();
    if (list.length != 1)
      throw Failure(Status.unsupportedEffectiveDate,
          'Sin vigencia única: $id en ${iso(at)}');
    return list.single;
  }

  Dec number(String id, DateTime at) => Dec.parse(get(id, at)['value']);
  int vacations(int years, DateTime at) {
    final rule = object(get('vacation_rule', at)['value'], 'vacation_rule');
    if (years < 1) return 0;
    if (years <= 5) return integer(rule['$years'], 'vacation_rule');
    return integer(rule['6-10'], 'vacation_rule') +
        integer(rule['fiveYearIncrement'], 'vacation_rule') *
            ((years - 6) ~/ 5);
  }

  String ref(String id, DateTime at) {
    final p = get(id, at);
    return '$id@${p['version']}[${p['from']}/${p['to']}]';
  }
}
