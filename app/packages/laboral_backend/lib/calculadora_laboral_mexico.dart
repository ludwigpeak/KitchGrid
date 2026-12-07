library;

export 'src/contracts.dart' show Json, Status, statusNames;
export 'src/parameters.dart';
export 'src/decimal.dart';
export 'src/benefits.dart' show anniversary, years, vacationDays, calendarDays;
export 'src/comparison.dart' show importObservations;
import 'src/contracts.dart';
import 'src/parameters.dart';
import 'src/benefits.dart';
import 'src/payroll.dart';
import 'src/comparison.dart';
import 'src/exemptions.dart';

class LaborEngine {
  final Parameters parameters;
  LaborEngine(this.parameters);
  Json calculate(Json request) => guarded(() => _calculate(request));
  Json _calculate(Json request) {
    final modules = <String, dynamic>{};
    final scope = guarded(() {
      final s = object(request['scenario'], 'scenario');
      if (s['regime'] != 'PRIVATE_LFT' ||
          s['salaryType'] != 'FIXED' ||
          s['insurance'] != 'ORDINARY_IMSS')
        unsupported('Solo sector privado LFT, salario fijo e IMSS ordinario');
      for (final flag in [
        'pensionerReentry',
        'absences',
        'incapacities',
        'salaryChanges',
        'separation',
        'overtime',
        'sundayPremium',
        'holidayWork',
        'specialRegime'
      ]) {
        if (s[flag] != false) {
          if (s[flag] == true) unsupported('Escenario excluido: $flag');
          missing('scenario.$flag requiere confirmación false');
        }
      }
      return outcome(Status.calculated);
    });
    if (request['benefits'] != null)
      modules['benefits'] = scope['status'] == 'CALCULATED'
          ? guarded(() =>
              benefits(object(request['benefits'], 'benefits'), parameters))
          : scope;
    if (request['payroll'] != null) {
      if (scope['status'] != 'CALCULATED') {
        for (final name in ['isr', 'imss', 'net']) modules[name] = scope;
      } else {
        Json? input;
        PayrollContext? context;
        final parsed = guarded(() {
          input = object(request['payroll'], 'payroll');
          context = PayrollContext(input!);
          return outcome(Status.calculated);
        });
        modules['isr'] =
            context == null ? parsed : guarded(() => isr(context!, parameters));
        modules['imss'] = context == null
            ? parsed
            : guarded(() => imss(context!, parameters));
        modules['net'] = input == null
            ? parsed
            : guarded(() => net(input!, modules['isr'], modules['imss']));
        if (input != null &&
            input!['extraordinaryPayments'] is! List &&
            input!['extraordinaryPayments'] != null) {
          modules['extraordinary'] = outcome(Status.invalidInput,
              missingData: ['extraordinaryPayments requiere lista']);
        } else if (input != null &&
            (input!['extraordinaryPayments'] as List? ?? []).isNotEmpty)
          modules['extraordinary'] = outcome(Status.unsupportedScenario,
              values: {
                'reportedPayments': input!['extraordinaryPayments'],
                'fiscalStatus': 'PENDING'
              },
              missingData: [
                'Método fiscal extraordinario no implementado; no calcula neto con estos pagos'
              ],
              articles: [
                'LISR 93 XIV–XV',
                'RLISR 174 revisado'
              ]);
      }
    }
    if (request['comparison'] != null)
      modules['comparison'] = guarded(
          () => compareSalaries(object(request['comparison'], 'comparison')));
    if (request['extraordinaryExemptionInfo'] != null)
      modules['extraordinaryExemptionInfo'] = scope['status'] == 'CALCULATED'
          ? guarded(() => exemptionInfo(
              object(request['extraordinaryExemptionInfo'],
                  'extraordinaryExemptionInfo'),
              parameters))
          : scope;
    if (request['ptu'] == true)
      modules['ptu'] = outcome(Status.calculated, values: {
        'informationalOnly': true,
        'explanation':
            'PTU depende de utilidad repartible, elegibilidad, días y salarios de toda la plantilla. Reparto en dos mitades: días y salarios. Hay empresas exceptuadas; eventuales requieren 60 días. Tope individual: tres meses de salario o promedio de PTU de tres años, el más favorable. No se estima importe.',
        'source': 'https://www.diputados.gob.mx/LeyesBiblio/pdf/LFT.pdf'
      }, articles: [
        'LFT 117–131; 123; 126; 127 I,VII,VIII'
      ], steps: [
        'Información únicamente; sin importe presunto.'
      ]);
    return {
      'schemaVersion': '1.0',
      'parameterBundleVersion': parameters.data['version'],
      'submittedInputs': request,
      'normalizedInputs': _normalize(request),
      'scope': scope,
      'modules': modules
    };
  }

  Json _normalize(Json request) {
    final output = <String, dynamic>{...request};
    for (final module in ['benefits', 'payroll']) {
      if (request[module] is! Json) continue;
      final i = <String, dynamic>{...request[module]};
      for (final key in [
        'aguinaldoDays',
        'vacationPremium',
        'contractVacationDays',
        if (module == 'benefits') ...['vacationsTaken', 'aguinaldoPaid'],
        if (module == 'payroll') ...[
          'professionalMinimum',
          'reportedSbc',
          'reportedSbcSegments',
          'uniformBenefitsKnown',
          'otherIntegrableDaily',
          'otherEarnings',
          'onlyGeneralMinimumInMonth',
          'subsidyEmployerSelected',
          'monthlyAccumulations',
          'deductions'
        ]
      ]) {
        try {
          i[key] = datum(i[key],
              assumed: module == 'benefits' && i[key] == null
                  ? {'aguinaldoDays': '15', 'vacationPremium': '0.25'}[key]
                  : null);
        } on Failure {
          /* Invalid data remains visible; module already reports invalid input. */
        }
      }
      output[module] = i;
    }
    return output;
  }
}
