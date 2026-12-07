import 'dart:convert';
import 'dart:io';
import '../packages/laboral_backend/lib/calculadora_laboral_mexico.dart';
import 'check.dart';

void main() {
  final root=File.fromUri(Platform.script).parent.parent;
  final parameters=Parameters(jsonDecode(File('${root.path}/assets/parameters_2026.json').readAsStringSync()));
  final fixture=jsonDecode(File('${root.path}/test/fixtures/payroll_monthly.json').readAsStringSync()) as Map<String,dynamic>;
  final engine=LaborEngine(parameters);
  test('integration ordinary payroll retained from corrected backend',(){
    final out=engine.calculate(fixture);
    expect(out['modules']['isr']['values']['withheld'],'1402.82');
    expect(out['modules']['imss']['values']['workerTotal'],'368.26');
    expect(out['modules']['net']['values']['net'],'13228.92');
  });
  test('AC-28 unknown deduction blocks net',(){
    final request=jsonDecode(jsonEncode(fixture)) as Map<String,dynamic>;
    request['payroll']['deductions']={'state':'UNKNOWN'};
    expect(engine.calculate(request)['modules']['net']['status'],'INSUFFICIENT_DATA');
  });
  test('AC-29 2027 outside parameter window',(){
    final request=jsonDecode(jsonEncode(fixture)) as Map<String,dynamic>;
    for(final key in ['periodStart','periodEnd','paymentDate']) {
      request['payroll'][key]=request['payroll'][key].toString().replaceFirst('2026','2027');
    }
    request['payroll']['monthlyAccumulations']['value']['month']='2027-02';
    expect(engine.calculate(request)['modules']['isr']['status'],'UNSUPPORTED_EFFECTIVE_DATE');
  });
}
