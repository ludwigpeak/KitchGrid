import 'contracts.dart';
import 'decimal.dart';
import 'parameters.dart';

/// Informational availability only. Does not implement withholding for extraordinary payments.
Json exemptionInfo(Json input, Parameters p) {
  final at = date(input['paymentDate']);
  final kind = input['kind'];
  if (!['AGUINALDO', 'VACATION_PREMIUM', 'PTU'].contains(kind))
    unsupported('Exención no implementada');
  final gross = Dec.parse(input['gross']);
  if (gross < Dec.zero) invalid('Bruto negativo');
  final general = datum(input['generallyGranted']);
  if (kind != 'PTU' && general['state'] == 'UNKNOWN')
    missing('generallyGranted: supuesto de LISR 93 XIV');
  if (kind != 'PTU' && general['value'] is! bool)
    invalid('generallyGranted requiere booleano');
  final eligible = kind == 'PTU' || general['value'] == true;
  final used = datum(input['annualExemptConsumed']);
  final multiplier = p.number('exemption_$kind', at);
  final ceiling = p.number('uma_daily', at) * multiplier;
  final result = <String, dynamic>{
    'reportedGross': gross.fixed(),
    'annualCeilingAtPaymentDate': ceiling.fixed(),
    'unit': 'MXN; UMA diaria',
    'fiscalPaymentStatus': 'PENDING',
    'withholdingStatus': 'UNSUPPORTED_SCENARIO'
  };
  final missingData = <String>[];
  if (used['state'] == 'UNKNOWN') {
    missingData.add(
        'Exención utilizada en pagos anteriores del mismo ejercicio y concepto');
    result['potentialExemptRange'] = {
      'min': '0.00',
      'max': eligible ? gross.min(ceiling).fixed() : '0.00'
    };
  } else {
    final v = object(used['value'], 'annualExemptConsumed.value');
    if (v['year'] != at.year || v['kind'] != kind)
      invalid('Acumulado anual de otro ejercicio/concepto');
    final consumed = Dec.parse(v['amount']);
    if (consumed < Dec.zero) invalid('Exención consumida negativa');
    final available = (ceiling - consumed).max(Dec.zero);
    final exempt = eligible ? gross.min(available) : Dec.zero;
    result.addAll({
      'annualExemptConsumed': consumed.fixed(),
      'availableExemption': available.fixed(),
      'potentialExempt': exempt.fixed(),
      'potentialTaxable': (gross - exempt).fixed()
    });
  }
  return outcome(
      used['state'] == 'UNKNOWN' ? Status.insufficientData : Status.estimated,
      values: result,
      missingData: missingData,
      assumptions: [
        'Disponibilidad informativa con UMA vigente al pago; no calcula ISR ni integra pagos al neto.',
        'Acumulado monetario por concepto y año: no reiniciar el límite en cada pago.'
      ],
      articles: [
        'LISR 93 XIV (límites), XV (excedentes)',
        'CPEUM desindexación 27/01/2016 transitorio tercero'
      ],
      steps: [
        'techo = UMA diaria × multiplicador; disponible = max(0, techo − exención consumida); potencial exento = min(bruto, disponible)'
      ],
      parameters: [
        p.ref('uma_daily', at),
        p.ref('exemption_$kind', at)
      ]);
}
