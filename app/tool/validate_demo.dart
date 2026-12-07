import 'dart:convert';
import 'dart:io';
import '../lib/domain.dart';

void main(List<String> args) {
  if(args.length != 1) throw ArgumentError('Indica el archivo JSON');
  final state=Map<String,dynamic>.from(jsonDecode(File(args.single).readAsStringSync()));
  validateState(state);
  final engine=CatalogEngine(List<Row>.from(state['products']),List<Row>.from(state['recipes']));
  final costs=<String,Row>{};
  for(final r in List<Row>.from(state['recipes'])) {
    costs[r['id']]={'name':r['name'],'unitCost':engine.cost(r['id']).perPortion.fixed(8)};
  }
  print(jsonEncode({'valid':true,'products':state['products'].length,'recipes':state['recipes'].length,'costs':costs}));
}
