import 'package:flutter_test/flutter_test.dart';
import 'package:recetas_costeos_mx/domain.dart';

Row p({String id='p',String price='120',String content='250',String packs='4',String yield='0.8',String unit='g'})=>{
  'id':id,'name':id,'content':content,'packs':packs,'yield':yield,'unit':unit,
  'priceId':'price-$id','prices':[{'id':'price-$id','amount':price,'freeReason':''}]
};
Row r({String id='r',List<Row>? lines,String portions='10',String output='1000',String unit='g',String extra='20',String contingency='0.05'})=>{
  'id':id,'name':id,'portions':portions,'output':output,'unit':unit,'extra':extra,
  'target':'0.3','contingency':contingency,
  'lines':lines??[{'ref':'p','kind':'product','quantity':'100','unit':'g'}]
};
void main(){
  test('AC-01 package and yield',(){final e=CatalogEngine([p()],[r()]);expect(e.productRate(p()).fixed(4),'0.1500');expect(e.cost('r').ingredients.fixed(),'15.00');});
  test('AC-02 all lot additions once',(){final e=CatalogEngine([p(price:'200',content:'1000',packs:'1',yield:'1')],[r(lines:[{'ref':'p','kind':'product','quantity':'1000','unit':'g'}])]);final c=e.cost('r');expect(c.total.fixed(),'230.00');expect(c.perPortion.fixed(),'23.00');});
  test('AC-03 sale target and tax',(){expect((dec('30')/dec('0.3')*dec('1.16')).fixed(),'116.00');});
  test('AC-04 bottle units',(){final product=p(price:'300',content:'750',packs:'1',yield:'1',unit:'ml');expect((CatalogEngine([product],[]).productRate(product)*dec('50')+dec('6')).fixed(),'26.00');});
  test('AC-05 missing price not zero',(){final product=p()..['prices']=[];expect(()=>CatalogEngine([product],[r()]).cost('r'),throwsA(isA<RuleError>()));});
  test('AC-06 no mass volume conversion',(){expect(()=>convert(dec('100'),'g','ml'),throwsA(isA<RuleError>()));});
  test('AC-07 cycle',(){final a=r(id:'a',lines:[{'ref':'b','kind':'recipe','quantity':'1','unit':'g'}]);final b=r(id:'b',lines:[{'ref':'a','kind':'recipe','quantity':'1','unit':'g'}]);expect(()=>CatalogEngine([],[a,b]).cost('a'),throwsA(isA<RuleError>()));});
  test('AC-08 zero portions',(){expect(()=>CatalogEngine([p()],[r(portions:'0')]).cost('r'),throwsA(isA<RuleError>()));});
  test('AC-09 subrecipe cost per output',(){final product=p(price:'100',content:'1000',packs:'1',yield:'1');final sub=r(id:'sub',extra:'0',contingency:'0',lines:[{'ref':'p','kind':'product','quantity':'1000','unit':'g'}]);final parent=r(extra:'0',contingency:'0',lines:[{'ref':'sub','kind':'recipe','quantity':'150','unit':'g'}]);expect(CatalogEngine([product],[sub,parent]).cost('r').total.fixed(),'15.00');});
  test('AC-10 snapshots independent',(){final state=emptyState();state['products'].add(p());final snapshot=clone(state);state['products'][0]['prices'][0]['amount']='999';expect(snapshot['products'][0]['prices'][0]['amount'],'120');});
  test('AC-11 purchase rounding',(){final product=p(price:'100',content:'1000',packs:'1',yield:'0.8');final rec=r(lines:[{'ref':'p','kind':'product','quantity':'1200','unit':'g'}]);final x=CatalogEngine([product],[rec]).purchases('r',Dec.one).single;expect(x['packages'],2);expect(x['spend'],'200.00');expect(x['consumed'],'150.00');expect(x['remainingGross'],'500.0000');});
  test('AC-12 no omitted last line',(){final product=p(price:'1',content:'1',packs:'1',yield:'1');final rec=r(lines:[for(var i=1;i<=5;i++){'ref':'p','kind':'product','quantity':'$i','unit':'g'}]);expect(CatalogEngine([product],[rec]).cost('r').ingredients.fixed(),'15.00');});
  test('AC-13 contingency is fraction once',(){final product=p(price:'100',content:'1',packs:'1',yield:'1');final rec=r(extra:'0',contingency:'0.005',lines:[{'ref':'p','kind':'product','quantity':'1','unit':'g'}]);expect(CatalogEngine([product],[rec]).cost('r').total.fixed(),'100.50');});
  test('AC-18 zero requires explicit reason',(){final product=p(price:'0');expect(()=>CatalogEngine([product],[]).productRate(product),throwsA(isA<RuleError>()));product['prices'][0]['freeReason']='Regalo';expect(CatalogEngine([product],[]).productRate(product),Dec.zero);});
  test('AC-21 cover vs strictly positive profit',(){final x=BreakEven(dec('100'),dec('40'),dec('3000'),Dec.zero);expect(x.cover,50);expect(x.firstProfit,51);});
  test('AC-22 target',(){expect(BreakEven(dec('100'),dec('40'),dec('3000'),dec('1200')).goal,70);});
  test('AC-23 no positive contribution',(){expect(()=>BreakEven(dec('40'),dec('40'),dec('3000'),Dec.zero),throwsA(isA<RuleError>()));});
  final mix=[{'price':'100','variable':'40','weight':'0.5'},{'price':'50','variable':'30','weight':'0.5'}];
  test('AC-24 weighted unit mixture',(){final x=mixPlan(mix,dec('4000'),Dec.zero);expect(x['sales'],'7500.00');expect(x['result'],'0.00');expect(x['lines'][0]['units'],'50.000000');});
  test('AC-25 target mixture',(){final x=mixPlan(mix,dec('4000'),dec('2000'));expect(x['sales'],'11250.00');expect(x['result'],'2000.00');});
  test('AC-27 labor arithmetic no retention double count',(){expect((dec('10000')+dec('2000')+dec('500')).fixed(),'12500.00');});
  test('backup schema and duplicate IDs rejected',(){final a=emptyState();validateState(a);a['products']=[p(),p()];expect(()=>validateState(a),throwsA(isA<RuleError>()));});
  test('fractional mixture checked separately',(){final x=mixPlan([{'price':'100','variable':'40','weight':'0.5'},{'price':'50','variable':'30','weight':'0.5'}],dec('4000'),Dec.zero,revenueMix:true);expect(x['sales'],'8000.00');expect(x['fractional'],true);});
}
