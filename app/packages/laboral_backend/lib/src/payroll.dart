import 'contracts.dart';
import 'decimal.dart';
import 'parameters.dart';
import 'benefits.dart';

Dec nonnegative(Object? x, String name) {
  if (x == null) missing(name);
  final v = Dec.parse(x);
  if (v < Dec.zero) invalid('$name negativo');
  return v;
}

class PayrollContext {
  final Json input;
  final DateTime start, end, pay;
  final Dec daily, gross;
  final int paidDays, insuredDays;
  final String frequency;
  PayrollContext._(this.input, this.start, this.end, this.pay, this.daily,
      this.gross, this.paidDays, this.insuredDays, this.frequency);
  factory PayrollContext(Json i) {
    final start = date(i['periodStart']),
        end = date(i['periodEnd']),
        pay = date(i['paymentDate']);
    if (end.isBefore(start) ||
        pay.isBefore(end) ||
        end.difference(start).inDays > 62) invalid('Periodo/pago incoherente');
    final daily = salary(i),
        paid = integer(i['paidDays'], 'paidDays', min: 1, max: 62),
        insured = integer(i['insuredDays'], 'insuredDays',
            max: end.difference(start).inDays + 1);
    final f = i['frequency'] as String;
    Dec gross;
    switch (i['payConvention']) {
      case 'CONTRACT_FULL':
        if (f == 'DAILY')
          invalid('CONTRACT_FULL requiere semana, quincena o mes');
        final expected = {'WEEKLY': 7, 'FORTNIGHTLY': 15, 'MONTHLY': 30}[f];
        if (paid != expected)
          invalid('Días remunerados incompatibles con contrato completo');
        if (f == 'MONTHLY' &&
            (start.day != 1 ||
                start.month != end.month ||
                end.day != DateTime.utc(end.year, end.month + 1, 0).day))
          invalid('Mes contractual requiere mes natural completo');
        if (f == 'WEEKLY' && end.difference(start).inDays != 6)
          invalid('Semana requiere siete días');
        if (f == 'FORTNIGHTLY' &&
            !((start.day == 1 && end.day == 15 && start.month == end.month) ||
                (start.day == 16 &&
                    end.day == DateTime.utc(end.year, end.month + 1, 0).day &&
                    start.month == end.month)))
          invalid('Quincena contractual requiere mitad de mes');
        gross = Dec.parse(i['salary']);
      case 'DAILY_PRORATA':
        if (paid > end.difference(start).inDays + 1)
          invalid('Días remunerados exceden periodo parcial');
        gross = daily * Dec.i(paid);
      default:
        missing('payConvention: CONTRACT_FULL o DAILY_PRORATA');
    }
    if (i['location'] is! String || (i['location'] as String).isEmpty)
      missing('location');
    if (!['GENERAL', 'ZLFN'].contains(i['zone'])) missing('zone confirmada');
    final h = i['hireDate'] == null ? null : date(i['hireDate']);
    if (h != null && h.isAfter(start))
      invalid('Periodo inicia antes del ingreso');
    return PayrollContext._(
        i, start, end, pay, daily, gross.rounded(), paid, insured, f);
  }
}

Json tariff(Dec base, String frequency, DateTime at, Parameters p) {
  final param = p.get('isr_$frequency', at);
  base = base.rounded();
  if (base == Dec.zero)
    return {
      'tax': '0.00',
      'exactTax': Dec.zero,
      'base': '0.00',
      'bracket': null
    };
  final rows = (param['value'] as List).cast<Json>();
  final row = rows
      .where((r) =>
          base >= Dec.parse(r['lower']) &&
          (r['upper'] == null || base <= Dec.parse(r['upper'])))
      .toList();
  if (row.length != 1) invalid('Base fuera de tarifa');
  final r = row.single, excess = base - Dec.parse(r['lower']);
  final tax =
      Dec.parse(r['fixed']) + excess * Dec.parse(r['percent']) / Dec.i(100);
  return {
    'base': base.fixed(),
    'bracket': r,
    'excess': excess.fixed(),
    'tax': tax.fixed(),
    'exactTax': tax
  };
}

Json isr(PayrollContext c, Parameters p) {
  final i = c.input;
  if (c.daily < p.number('minimum_${i['zone']}', c.pay))
    invalid('Salario diario inferior al mínimo general');
  if ((i['extraordinaryPayments'] as List? ?? []).isNotEmpty)
    unsupported(
        'Pagos extraordinarios: bruto laboral separado; método fiscal aún no soportado');
  final extras = datum(i['otherEarnings']);
  if (extras['state'] == 'UNKNOWN')
    missing('otherEarnings: confirmar lista vacía o percepciones');
  var gross = c.gross, exempt = Dec.zero;
  final classifications = <Json>[];
  for (final item in extras['value'] as List) {
    final e = object(item, 'percepción');
    // Only ordinary fixed taxable cash components. Exempt complex benefits need their own verified rule.
    if (e['kind'] != 'FIXED_TAXABLE_CASH')
      unsupported('Percepción sin regla fiscal implementada');
    final v = nonnegative(e['amount'], 'amount');
    gross += v.rounded();
    classifications.add({
      'id': e['id'],
      'gross': v.fixed(),
      'taxable': v.fixed(),
      'exempt': '0.00',
      'article': 'LISR 94 p1'
    });
  }
  final base = (gross - exempt).rounded();
  final employer = datum(i['subsidyEmployerSelected']);
  if (employer['state'] == 'UNKNOWN')
    missing(
        'subsidyEmployerSelected: confirmar elegibilidad de este retenedor');
  if (employer['value'] is! bool)
    invalid('subsidyEmployerSelected requiere booleano');
  final mode = i['isrMethod'];
  if (!['MONTHLY', 'ISOLATED'].contains(mode))
    unsupported('Método ISR no implementado (incluye ajuste anual)');
  var frequency = c.frequency;
  final assumptions = <String>[];
  var estimation = mode == 'ISOLATED';
  Dec priorBase = Dec.zero, priorWithheld = Dec.zero, priorSubsidy = Dec.zero;
  var monthlyBase = base;
  var subsidyDays = c.paidDays;
  int? monthlySubsidyDays;
  final monthly = datum(i['monthlyAccumulations']);
  if (mode == 'MONTHLY') {
    if (c.start.month != c.end.month ||
        c.end.month != c.pay.month ||
        c.end.year != c.pay.year)
      unsupported('Determinación mensual requiere mismo mes de pago y periodo');
    if (monthly['state'] == 'UNKNOWN')
      missing('monthlyAccumulations y confirmación de cierre mensual');
    final m = object(monthly['value'], 'monthlyAccumulations');
    if (m['month'] != iso(c.pay).substring(0, 7) || m['closed'] != true)
      missing('Acumulado del mes de pago cerrado');
    priorBase = nonnegative(m['taxableBefore'], 'taxableBefore');
    priorWithheld = nonnegative(m['withheldBefore'], 'withheldBefore');
    priorSubsidy =
        nonnegative(m['subsidyAppliedBefore'], 'subsidyAppliedBefore');
    monthlyBase = priorBase + base;
    if (m['fullMonth'] is! bool)
      missing(
          'monthlyAccumulations.fullMonth: confirmar mes completo o parcial');
    if (m['fullMonth'] == false)
      monthlySubsidyDays = integer(
          m['subsidyPaidDaysTotal'], 'subsidyPaidDaysTotal',
          min: 1, max: 31);
    frequency = 'MONTHLY';
    estimation = monthly['state'] == 'ASSUMED' ||
        extras['state'] == 'ASSUMED' ||
        employer['state'] == 'ASSUMED';
  } else {
    if (!['WEEKLY', 'FORTNIGHTLY'].contains(frequency))
      unsupported('Estimación aislada requiere tarifa 7 o 15 días');
    final fiscalDays =
        integer(i['taxPeriodDays'], 'taxPeriodDays', min: 1, max: 15);
    if (fiscalDays != {'WEEKLY': 7, 'FORTNIGHTLY': 15}[frequency])
      unsupported('Periodo fiscal sin tarifa verificada');
    subsidyDays = fiscalDays;
    if (monthly['state'] != 'UNKNOWN') {
      final m = object(monthly['value'], 'monthlyAccumulations');
      if (m['month'] != iso(c.pay).substring(0, 7))
        invalid('Mes acumulado contradictorio');
      monthlyBase =
          nonnegative(m['expectedTotalTaxable'], 'expectedTotalTaxable');
      if (monthlyBase < base) invalid('Acumulado menor que pago actual');
      priorSubsidy =
          nonnegative(m['subsidyAppliedBefore'], 'subsidyAppliedBefore');
    } else {
      monthlyBase = base * Dec.parse('30.4') / Dec.i(fiscalDays);
      assumptions.add(
          'Elegibilidad subsidio inferida de equivalente mensual; requiere ajustes y acumulados reales.');
    }
    if (c.start.month != c.end.month)
      unsupported(
          'ISR aislado entre meses requiere distribución de pagos por mes; IMSS sí segmenta');
  }
  final min = p.number('minimum_${i['zone']}', c.pay);
  final onlyMinimum = datum(i['onlyGeneralMinimumInMonth']);
  if (onlyMinimum['state'] != 'UNKNOWN' && onlyMinimum['value'] is! bool)
    invalid('onlyGeneralMinimumInMonth requiere booleano');
  if (onlyMinimum['state'] == 'UNKNOWN' && c.daily == min)
    missing('Confirmar supuesto de no retención de LISR 96 antes de calcular');
  if (onlyMinimum['state'] == 'ASSUMED') estimation = true;
  if (onlyMinimum['value'] == true &&
      mode == 'MONTHLY' &&
      c.frequency == 'MONTHLY' &&
      i['payConvention'] == 'CONTRACT_FULL' &&
      priorBase > Dec.zero)
    invalid(
        'Mes completo ya pagado al mínimo incompatible con ingreso previo adicional');
  if (onlyMinimum['state'] != 'UNKNOWN' &&
      onlyMinimum['value'] == true &&
      (c.daily.compareTo(min) != 0 ||
          (extras['value'] as List).isNotEmpty ||
          (mode == 'MONTHLY' && monthlyBase > min * Dec.i(31))))
    invalid('Supuesto salario mínimo contradictorio');
  if (onlyMinimum['state'] == 'UNKNOWN') {
    estimation = true;
    assumptions.add('No se confirmó supuesto de no retención de LISR 96 p1.');
  }
  final t = tariff(mode == 'MONTHLY' ? monthlyBase : base, frequency, c.pay, p);
  final tax = t.remove('exactTax') as Dec;
  final monthlyCap =
      p.number('uma_monthly', c.pay) * p.number('subsidy_rate', c.pay);
  if (priorSubsidy > monthlyCap.rounded())
    invalid('Subsidio previo excede máximo mensual');
  var subsidy = employer['value'] == true &&
          monthlyBase <= p.number('subsidy_limit', c.pay)
      ? monthlyCap
      : Dec.zero;
  if (mode == 'ISOLATED' && subsidy > Dec.zero && monthly['state'] == 'UNKNOWN')
    missing(
        'Subsidio afectado: acumulados mensuales UNKNOWN; no asumir subsidio previo cero');
  if (mode == 'ISOLATED' &&
      i['payConvention'] == 'DAILY_PRORATA' &&
      (c.paidDays != subsidyDays ||
          c.end.difference(c.start).inDays + 1 != subsidyDays))
    unsupported(
        'Tarifa de 7/15 días no verificada para periodo parcial distinto');
  if (mode == 'MONTHLY' && subsidy > Dec.zero) {
    final m = object(monthly['value'], 'monthlyAccumulations');
    if (m['fullMonth'] == true &&
        priorBase == Dec.zero &&
        (c.start.day != 1 ||
            c.end.day != DateTime.utc(c.end.year, c.end.month + 1, 0).day ||
            (i['hireDate'] != null &&
                date(i['hireDate'])
                    .isAfter(DateTime.utc(c.pay.year, c.pay.month)))))
      invalid(
          'Subsidio de mes completo contradictorio con periodo/ingreso parcial sin acumulados previos');
    if (monthlySubsidyDays != null && monthlySubsidyDays < c.paidDays)
      invalid(
          'Días acumulados de subsidio menores que días remunerados actuales');
  }
  if (monthlySubsidyDays != null)
    subsidy = (subsidy *
            Dec.i(monthlySubsidyDays) /
            p.number('subsidy_divisor', c.pay))
        .min(monthlyCap);
  if (mode == 'ISOLATED')
    subsidy =
        (subsidy * Dec.i(subsidyDays) / p.number('subsidy_divisor', c.pay))
            .min((monthlyCap - priorSubsidy).max(Dec.zero));
  final applied = subsidy.min(tax);
  var withheld = (tax - applied).max(Dec.zero);
  if (mode == 'MONTHLY') withheld = withheld.rounded() - priorWithheld;
  if (onlyMinimum['state'] != 'UNKNOWN' && onlyMinimum['value'] == true)
    withheld = mode == 'MONTHLY' ? Dec.zero - priorWithheld : Dec.zero;
  // Negative monthly adjustment is reported separately, never silently paid as subsidy.
  return outcome(estimation ? Status.estimated : Status.calculated,
      values: {
        'paidGross': gross.fixed(),
        'taxableBase': base.fixed(),
        'exemptBase': exempt.fixed(),
        'classifications': classifications,
        'monthlyTaxableBase': monthlyBase.fixed(),
        'taxBeforeSubsidy': tax.fixed(),
        'subsidyEntitlement': subsidy.fixed(),
        'subsidyApplied':
            onlyMinimum['value'] == true ? '0.00' : applied.fixed(),
        'withheld': withheld.max(Dec.zero).fixed(),
        'monthlyOverwithholding': (Dec.zero - withheld).max(Dec.zero).fixed(),
        'priorWithheld': priorWithheld.fixed(),
        'priorSubsidyApplied': priorSubsidy.fixed(),
        'cashSubsidy': '0.00',
        'tariff': t,
        'method': mode
      },
      assumptions: assumptions,
      articles: [
        'LISR 94,96',
        'RLISR 176',
        'Decreto subsidio 2024 art segundo; reforma 31/12/2025'
      ],
      steps: [
        'base = bruto pagado − exentos; IMSS no se resta',
        'impuesto = cuota fija + (base − límite inferior) × tasa',
        'retención = max(0, impuesto − subsidio); cierre mensual resta retenciones previas'
      ],
      parameters: [
        p.ref('isr_$frequency', c.pay),
        p.ref('subsidy_rate', c.pay),
        p.ref('subsidy_limit', c.pay),
        p.ref('uma_monthly', c.pay)
      ]);
}

Json imss(PayrollContext c, Parameters p) {
  p.get('uma_daily', c.start);
  p.get('uma_daily', c.end);
  final i = c.input, reported = datum(i['reportedSbc']);
  final rawSegments = datum(i['reportedSbcSegments']);
  if (rawSegments['state'] != 'UNKNOWN' && reported['state'] != 'UNKNOWN')
    invalid('Usar SBC único o segmentado, no ambos');
  final benefitsKnown = datum(i['uniformBenefitsKnown']);
  final ag = datum(i['aguinaldoDays']),
      vp = datum(i['vacationPremium']),
      other = datum(i['otherIntegrableDaily']);
  final h = i['hireDate'] == null ? null : date(i['hireDate']);
  Dec? agValue, vpValue, otherValue;
  if (benefitsKnown['value'] == true && benefitsKnown['state'] != 'UNKNOWN') {
    if (h == null) missing('Fecha completa de ingreso para SBC estimado');
    if (ag['state'] == 'UNKNOWN' ||
        vp['state'] == 'UNKNOWN' ||
        other['state'] == 'UNKNOWN')
      missing('Prestaciones uniformes y otros integrables conocidos');
    agValue = knownNumber(ag, '15', Dec.i(15), 'aguinaldoDays');
    vpValue = knownNumber(vp, '0.25', Dec.parse('0.25'), 'vacationPremium');
    otherValue = nonnegative(other['value'], 'otherIntegrableDaily');
  }
  if (reported['state'] == 'UNKNOWN' &&
      rawSegments['state'] == 'UNKNOWN' &&
      agValue == null)
    missing('SBC informado o prestaciones conocidas para estimarlo');
  if (reported['state'] == 'UNKNOWN' &&
      rawSegments['state'] == 'UNKNOWN' &&
      datum(i['contractVacationDays'])['state'] == 'UNKNOWN')
    missing(
        'SBC estimado: confirmar vacaciones contractuales; UNKNOWN no acredita prestaciones completas');
  List<DateTime> insured;
  if (i['insuredDates'] != null) {
    insured = (i['insuredDates'] as List).map(date).toList()..sort();
    if (insured.length != c.insuredDays ||
        insured.map(iso).toSet().length != insured.length ||
        insured.any((d) => d.isBefore(c.start) || d.isAfter(c.end)))
      invalid('insuredDates contradictorio');
  } else {
    if (c.insuredDays != c.end.difference(c.start).inDays + 1)
      missing('insuredDates: distribución necesaria para cotización parcial');
    insured =
        List.generate(c.insuredDays, (n) => c.start.add(Duration(days: n)));
  }
  final rates = [
    'pension_medical',
    'cash_sickness',
    'disability_life',
    'old_age',
    'excess_sickness'
  ];
  final totals = {for (final r in rates) r: Dec.zero};
  final segments = <Json>[];
  final refs = <String>{};
  for (final day in insured) {
    final uma = p.number('uma_daily', day),
        minimum = p.number('minimum_${i['zone']}', day),
        cap = uma * p.number('sbc_cap', day);
    final professional = datum(i['professionalMinimum']);
    if (professional['state'] == 'UNKNOWN')
      missing(
          'professionalMinimum: confirmar null (no aplica) o mínimo diario');
    var wageFloor = minimum;
    if (professional['value'] != false)
      wageFloor = wageFloor
          .max(nonnegative(professional['value'], 'professionalMinimum'));
    if (c.daily < wageFloor)
      invalid('Salario diario inferior al mínimo aplicable');
    Dec? estimate;
    int? vac;
    if (agValue != null) {
      // First service year integrates the promised first-year entitlement, not zero earned days.
      vac = p.vacations(years(h!, day).clamp(1, 1000), day);
      final cv = datum(i['contractVacationDays']);
      if (cv['state'] != 'UNKNOWN')
        vac = integer(cv['value'], 'contractVacationDays', min: vac, max: 365);
      final factor = Dec.one +
          agValue / p.number('integration_denominator', day) +
          Dec.i(vac) * vpValue! / p.number('integration_denominator', day);
      estimate = c.daily * factor + otherValue!;
    }
    Dec sbc;
    if (rawSegments['state'] != 'UNKNOWN') {
      final list = (rawSegments['value'] as List)
          .cast<Json>()
          .where((s) =>
              !day.isBefore(date(s['from'])) && !day.isAfter(date(s['to'])))
          .toList();
      if (list.length != 1)
        invalid('SBC segmentado requiere cobertura única por fecha cotizada');
      sbc = nonnegative(list.single['sbc'], 'sbc');
    } else if (reported['state'] != 'UNKNOWN') {
      sbc = nonnegative(reported['value'], 'reportedSbc');
    } else {
      sbc = estimate!;
    }
    if (reported['state'] != 'UNKNOWN' || rawSegments['state'] != 'UNKNOWN') {
      if (sbc < minimum || sbc > cap)
        invalid(
            'SBC informado fuera de límites; no se corrige silenciosamente');
      // Lower bound only: mandatory first-year benefits are unavoidable fixed
      // components. Superior promises and later rights can raise this bound.
      final mandatory = (c.daily *
              (Dec.one +
                  (p.number('aguinaldo_min', day) +
                          Dec.i(p.vacations(1, day)) *
                              p.number('premium_min', day)) /
                      p.number('integration_denominator', day)))
          .min(cap)
          .rounded();
      if (sbc.rounded() < mandatory)
        invalid(
            'SBC informado excluye salario fijo y prestaciones mínimas obligatorias');
      if (estimate != null && sbc.rounded() < estimate.min(cap).rounded())
        invalid('SBC informado menor que componentes fijos conocidos');
    } else {
      sbc = sbc.max(minimum).min(cap);
    }
    final employerAbsorbs = c.daily.compareTo(wageFloor) == 0;
    final amounts = <String, String>{};
    final exacts = <String, Json>{};
    for (final r in rates) {
      final base = r == 'excess_sickness'
          ? (sbc - uma * p.number('sbc_threshold', day)).max(Dec.zero)
          : sbc;
      final amount = employerAbsorbs ? Dec.zero : base * p.number(r, day);
      totals[r] = totals[r]! + amount;
      amounts[r] = amount.fixed(8);
      exacts[r] = amount.exact;
      refs.add(p.ref(r, day));
    }
    refs.add(p.ref('uma_daily', day));
    refs.add(p.ref('minimum_${i['zone']}', day));
    refs.add(p.ref('sbc_cap', day));
    refs.add(p.ref('sbc_threshold', day));
    if (estimate != null) {
      refs.add(p.ref('integration_denominator', day));
      refs.add(p.ref('vacation_rule', day));
    }
    final key =
        '${sbc.exact}|${uma.fixed()}|$employerAbsorbs|$vac|${exacts.toString()}|${estimate?.exact}';
    if (segments.isNotEmpty &&
        segments.last['_key'] == key &&
        date(segments.last['to']).add(const Duration(days: 1)) == day) {
      segments.last['to'] = iso(day);
      segments.last['insuredDays']++;
    } else {
      segments.add({
        '_key': key,
        'from': iso(day),
        'to': iso(day),
        'insuredDays': 1,
        'sbcDaily': sbc.fixed(8),
        'sbcExact': sbc.exact,
        'estimatedSbcDaily': estimate?.fixed(8),
        'reportedMinusEstimated':
            estimate == null ? null : (sbc - estimate).fixed(8),
        'umaDaily': uma.fixed(),
        'capDaily': cap.fixed(),
        'employerAbsorbsWorkerShare': employerAbsorbs,
        'vacationDaysForIntegration': vac,
        'dailyContributions': amounts,
        'dailyContributionsExact': exacts
      });
    }
  }
  for (final s in segments) {
    s.remove('_key');
  }
  final rounded = {for (final r in rates) r: totals[r]!.rounded()};
  final total = rounded.values.fold(Dec.zero, (a, b) => a + b);
  return outcome(Status.estimated,
      values: {
        'segments': segments,
        'workerContributions': {for (final r in rates) r: rounded[r]!.fixed()},
        'workerTotal': total.fixed(),
        'sbcMode':
            reported['state'] == 'UNKNOWN' && rawSegments['state'] == 'UNKNOWN'
                ? 'ESTIMATED'
                : 'REPORTED'
      },
      assumptions: [
        'Retención estimada; no conciliada con SUA. Redondeo por ramo al final del periodo, no por día.',
        'Anualización uniforme de prestaciones fijas entre 365 días; no se integra otra vez sueldo de vacaciones.'
      ],
      articles: [
        'LSS 12 I,25 p2,27–30,34,36,38,106 II,107 II,147,168 II b',
        'LSS transitorio XIX original; UMA/desindexación'
      ],
      steps: [
        'factor = 1 + aguinaldo/365 + vacaciones×prima/365',
        'SBC estimado = diario×factor + integrables diarios; límite inferior SM general y superior 25 UMA',
        'cuota por ramo = base diaria × tasa × días cotizados; excedente sobre 3 UMA; art 36 absorción patronal'
      ],
      parameters: refs.toList());
}

Json net(Json i, Json tax, Json social) {
  if (!['CALCULATED', 'ESTIMATED'].contains(tax['status']) ||
      !['CALCULATED', 'ESTIMATED'].contains(social['status']))
    return outcome(Status.insufficientData,
        missingData: ['ISR/IMSS bloqueado; no se calcula neto']);
  final deductions = datum(i['deductions']);
  final missingD = <String>[];
  var total = Dec.zero;
  for (final name in ['infonavit', 'fonacot', 'alimony', 'other']) {
    final item = deductions['state'] == 'UNKNOWN'
        ? datum(null)
        : datum(object(deductions['value'], 'deductions')[name]);
    if (item['state'] == 'UNKNOWN') {
      missingD.add(name);
      continue;
    }
    total += nonnegative(item['value'], name).rounded();
  }
  final gross = Dec.parse(tax['values']['paidGross']),
      isr = Dec.parse(tax['values']['withheld']),
      imssValue = Dec.parse(social['values']['workerTotal']);
  if (missingD.isNotEmpty)
    return outcome(Status.insufficientData,
        values: {
          'subtotalBeforeUnknownDeductions':
              (gross - isr - imssValue - total).fixed(),
          'net': null,
          'mode': 'SUBTOTAL_ONLY',
          'reportedDeductions': total.fixed()
        },
        missingData: missingD,
        assumptions: [
          'Subtotal informativo; UNKNOWN impide determinar neto final.'
        ]);
  if (Dec.parse(tax['values']['monthlyOverwithholding']) > Dec.zero)
    return outcome(Status.insufficientData, missingData: [
      'Sobre-retención mensual: confirmar devolución/compensación y pago procedente antes del neto'
    ]);
  return outcome(Status.estimated,
      values: {
        'net': (gross - isr - imssValue - total).fixed(),
        'grossPaid': gross.fixed(),
        'isr': isr.fixed(),
        'workerImss': imssValue.fixed(),
        'reportedDeductions': total.fixed(),
        'mode': missingD.isEmpty
            ? 'NET_WITH_REPORTED_DEDUCTIONS'
            : 'NET_WITH_ESTIMATED_STANDARD_DEDUCTIONS'
      },
      missingData: missingD,
      assumptions: [
        if (missingD.isNotEmpty)
          'Deducciones UNKNOWN excluidas del subtotal; el neto final puede ser menor.',
        'Importes informados se restan; su autorización y límites requieren validación documental de LFT 97/110.'
      ],
      articles: ['LFT 97,110', 'LISR 96', 'LSS 38'],
      steps: [
        'neto = bruto efectivamente pagado − ISR − cuotas obreras − deducciones informadas; sin prestaciones solo acumuladas'
      ]);
}
