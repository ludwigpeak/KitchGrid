import 'contracts.dart';
import 'decimal.dart';
import 'parameters.dart';

DateTime anniversary(DateTime hire, int year) {
  final last = DateTime.utc(year, hire.month + 1, 0).day;
  return DateTime.utc(year, hire.month, hire.day > last ? last : hire.day);
}

int years(DateTime hire, DateTime at) {
  var y = at.year - hire.year;
  if (at.isBefore(anniversary(hire, at.year))) y--;
  return y;
}

int vacationDays(int y) => y < 1
    ? 0
    : y <= 5
        ? 10 + 2 * y
        : 22 + 2 * ((y - 6) ~/ 5);
int calendarDays(int year) =>
    DateTime.utc(year + 1).difference(DateTime.utc(year)).inDays;
Dec salary(Json input) {
  final a = Dec.parse(input['salary']);
  if (a <= Dec.zero) invalid('salary debe ser positivo');
  final divisors = {'DAILY': 1, 'WEEKLY': 7, 'FORTNIGHTLY': 15, 'MONTHLY': 30};
  final div = divisors[input['frequency']];
  if (div == null) invalid('Frecuencia inválida');
  return a / Dec.i(div);
}

List<DateTime> hireDates(Json input, DateTime cutoff) {
  if (input['hireDay'] != null && input['hireDate'] == null) {
    final y = integer(input['hireYear'], 'hireYear', min: 1900, max: 9999);
    final m = integer(input['hireMonth'], 'hireMonth', min: 1, max: 12);
    final d = integer(input['hireDay'], 'hireDay', min: 1, max: 31);
    return hireDates({
      ...input,
      'hireDate':
          '${y.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}'
    }, cutoff);
  }
  if (input['hireDate'] != null) {
    final h = date(input['hireDate']);
    if (h.isAfter(cutoff)) invalid('Ingreso posterior al corte');
    if (input['hireMonth'] != null && input['hireMonth'] != h.month ||
        input['hireYear'] != null && input['hireYear'] != h.year ||
        input['hireDay'] != null && input['hireDay'] != h.day)
      invalid('Ingreso contradictorio');
    return [h];
  }
  final y = integer(input['hireYear'], 'hireYear', min: 1900, max: 9999);
  final m = integer(input['hireMonth'], 'hireMonth', min: 1, max: 12);
  final start = DateTime.utc(y, m), end = DateTime.utc(y, m + 1, 0);
  if (start.isAfter(cutoff)) invalid('Mes de ingreso posterior al corte');
  final last = end.isAfter(cutoff) ? cutoff : end;
  // Every possible day, so ranges cannot miss an interior anniversary.
  return List.generate(last.day, (i) => DateTime.utc(y, m, i + 1));
}

Dec knownNumber(Object? x, String fallback, Dec minimum, String name) {
  final d = datum(x, assumed: fallback);
  if (d['state'] == 'UNKNOWN') missing(name);
  final v = Dec.parse(d['value']);
  if (v < minimum) invalid('$name inferior al mínimo');
  return v;
}

Json benefits(Json input, Parameters p) {
  final at = date(input['cutoff']);
  p.get('vacation_rule', at);
  p.get('aguinaldo_min', at);
  final daily = salary(input), hires = hireDates(input, at);
  final ag = knownNumber(
      input['aguinaldoDays'],
      p.number('aguinaldo_min', at).fixed(0),
      p.number('aguinaldo_min', at),
      'aguinaldoDays');
  final premium = knownNumber(
      input['vacationPremium'],
      p.number('premium_min', at).fixed(),
      p.number('premium_min', at),
      'vacationPremium');
  final contract = datum(input['contractVacationDays']);
  final scenarios = <Json>[];
  for (final h in hires) {
    final y = years(h, at),
        start = anniversary(h, h.year + y),
        next = anniversary(h, h.year + y + 1);
    if (input['manualYears'] != null && input['manualYears'] != y)
      invalid(
          'Antigüedad manual contradictoria o no verificable con día desconocido');
    final calStart = DateTime.utc(at.year),
        calEnd = DateTime.utc(at.year, 12, 31);
    final since = h.isAfter(calStart) ? h : calStart;
    final days = at.difference(since).inDays + 1, denom = calendarDays(at.year);
    var vac = p.vacations(y, at);
    if (contract['state'] != 'UNKNOWN') {
      final v = integer(contract['value'], 'contractVacationDays',
          min: p.vacations(y < 1 ? 1 : y, at), max: 365);
      if (y >= 1) vac = v;
    }
    final annual = daily * ag, accrued = annual * Dec.i(days) / Dec.i(denom);
    final projection =
        annual * Dec.i(calEnd.difference(since).inDays + 1) / Dec.i(denom);
    final prima = daily * Dec.i(vac) * premium;
    final s = <String, dynamic>{
      'hireDate': iso(h),
      'completedYears': y,
      'serviceYearStart': iso(start),
      'serviceYearEnd': iso(next.subtract(const Duration(days: 1))),
      'partialServiceDays': at.difference(start).inDays + 1,
      'serviceYearDays': next.difference(start).inDays,
      'calendarComputableDays': days,
      'calendarDenominatorDays': denom,
      'annualAguinaldo': annual.fixed(),
      'accruedAguinaldo': accrued.fixed(),
      'projectedAguinaldo': projection.fixed(),
      'annualVacationDays': vac,
      'annualVacationPremium': prima.fixed(),
      'extraordinaryTaxStatus': 'INSUFFICIENT_DATA'
    };
    final use = datum(input['vacationsTaken']);
    if (use['state'] != 'UNKNOWN') {
      final u = object(use['value'], 'vacationsTaken.value');
      if (u['serviceYearStart'] != iso(anniversary(h, h.year + y - 1)) || y < 1)
        invalid('Disfrute requiere periodo del derecho anual ya adquirido');
      final taken = integer(u['days'], 'days', max: vac);
      s['vacationBalanceDays'] = vac - taken;
    }
    if (input['aguinaldoPaid'] != null) {
      final paid = datum(input['aguinaldoPaid']);
      if (paid['state'] != 'UNKNOWN') {
        final v = object(paid['value'], 'aguinaldoPaid');
        if (v['year'] != at.year)
          invalid('Aguinaldo pagado corresponde a otro año');
        final amount = Dec.parse(v['amount']);
        if (amount < Dec.zero) invalid('Pago negativo');
        s['accruedLessReportedPayments'] = (accrued - amount).fixed();
      }
    }
    scenarios.add(s);
  }
  final ranges = <String, dynamic>{};
  for (final key in [
    'completedYears',
    'partialServiceDays',
    'calendarComputableDays',
    'annualVacationDays',
    'annualAguinaldo',
    'accruedAguinaldo',
    'projectedAguinaldo',
    'annualVacationPremium'
  ]) {
    final values = scenarios.map((s) => s[key]).toList();
    if (values.first is int) {
      final v = values.cast<int>()..sort();
      ranges[key] = {'min': v.first, 'max': v.last};
    } else {
      final v = values.map((x) => Dec.parse(x)).toList()..sort();
      ranges[key] = {'min': v.first.fixed(), 'max': v.last.fixed()};
    }
  }
  final assumed = [
    if (hires.length > 1 || input['hireDate'] == null)
      'Día de ingreso desconocido: se evaluaron todas las fechas posibles hasta el corte.',
    'Continuidad; días computables inclusivos. Aguinaldo sobre año calendario real de 365/366 días; convención aritmética, no texto de LFT.',
    '29/02 se celebra 28/02 en años no bisiestos; convención explícita.',
    'Proyección supone continuidad y salario actual hasta cierre. Prima anual es valoración bruta, no pago adicional de vacaciones.',
    if (input['aguinaldoDays'] == null) 'Aguinaldo mínimo ASSUMED: 15 días.',
    if (input['vacationPremium'] == null) 'Prima mínima ASSUMED: 25%.'
  ];
  return outcome(Status.estimated,
      values: {
        'ordinaryDailySalary': daily.fixed(8),
        'equivalences': {
          'daily': daily.fixed(),
          'weekly': (daily * Dec.i(7)).fixed(),
          'fortnightly': (daily * Dec.i(15)).fixed(),
          'monthly30': (daily * Dec.i(30)).fixed()
        },
        'hirePrecision': input['hireDate'] == null && input['hireDay'] == null
            ? 'MONTH'
            : 'DAY',
        'scenarios': scenarios,
        'ranges': ranges,
        'laborIntegratedSalary': {
          'status': 'INSUFFICIENT_DATA',
          'reason': 'LFT 84 exige componentes; no se sustituye con SBC.'
        }
      },
      assumptions: assumed,
      missingData: [
        if (contract['state'] == 'UNKNOWN')
          'Prestaciones contractuales superiores desconocidas; se usa mínimo legal.',
        if (input['vacationsTaken'] == null)
          'Disfrute y periodos: no se informa saldo.'
      ],
      articles: [
        'LFT 25, 76–85, 87',
        'LSS 29 II (conversión exclusivamente para cotización)'
      ],
      steps: [
        'diario = salario/divisor contractual 1/7/15/30; equivalencias informativas',
        'aguinaldo anual = diario × días; acumulado = anual × días computables/días calendario',
        'prima anual = diario × vacaciones × porcentaje'
      ],
      parameters: [
        p.ref('vacation_rule', at),
        p.ref('aguinaldo_min', at),
        p.ref('premium_min', at)
      ]);
}
