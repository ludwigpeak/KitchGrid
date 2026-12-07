import 'dart:convert';
import 'dart:io';
import '../lib/domain.dart';

void main(List<String> args) {
  final file=File(args.single);
  final s=Map<String,dynamic>.from(jsonDecode(file.readAsStringSync()));
  validateState(s);
  final engine=CatalogEngine(List<Row>.from(s['products']),List<Row>.from(s['recipes']));
  final quantities={'chilaquiles':'400','pollo-arroz':'300','limonada':'900'};
  s['sales']=[for(final entry in quantities.entries) {
    'id':'demo-kitchgrid-sale-${entry.key}',
    'recipeId':'demo-kitchgrid-recipe-${entry.key}',
    'name':engine.recipe('demo-kitchgrid-recipe-${entry.key}')['name'],
    'date':DateTime.now().toIso8601String().substring(0,10),
    'quantity':entry.value,
    'price':engine.recipe('demo-kitchgrid-recipe-${entry.key}')['price'],
    'variable':engine.cost('demo-kitchgrid-recipe-${entry.key}').perPortion.fixed(12),
    'fictional':true,
  }];
  final fixed=sum(List<Row>.from(s['expenses']).map((r)=>dec(r['amount'])))+
    sum(List<Row>.from(s['employees']).map((r)=>dec(r['gross'])+dec(r['charges'])+dec(r['provision'])));
  final sales=sum(List<Row>.from(s['sales']).map((r)=>dec(r['quantity'])*dec(r['price'])));
  final variable=sum(List<Row>.from(s['sales']).map((r)=>dec(r['quantity'])*dec(r['variable'])));
  final weights={'chilaquiles':'0.25','pollo-arroz':'0.1875','limonada':'0.5625'};
  final rows=[for(final e in weights.entries){'name':e.key,'weight':e.value,
    'price':engine.recipe('demo-kitchgrid-recipe-${e.key}')['price'],
    'variable':engine.cost('demo-kitchgrid-recipe-${e.key}').perPortion.fixed(12)}];
  s['demo']['expected']={'fixed':fixed.fixed(),'sales':sales.fixed(),'variable':variable.fixed(),
    'result':(sales-variable-fixed).fixed(),'mixPercent':{'Chilaquiles':'25','Pollo con arroz':'18.75','Limonada':'56.25'},
    'breakEven':mixPlan(rows,fixed,Dec.zero),'goal':mixPlan(rows,fixed,dec('15000'))};
  validateState(s);
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(s));
  print(jsonEncode(s['demo']['expected']));
}
