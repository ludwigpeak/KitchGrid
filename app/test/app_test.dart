import 'package:flutter_test/flutter_test.dart';
import 'package:recetas_costeos_mx/main.dart';
import 'package:recetas_costeos_mx/store.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(AppStore.channel,(call) async=>null));
  testWidgets('empty dashboard and catalog navigation', (tester) async {
    await tester.pumpWidget(const RecipesApp());await tester.pumpAndSettle();
    expect(find.text('Tu negocio, en números'),findsOneWidget);
    await tester.tap(find.text('Productos'));await tester.pumpAndSettle();
    expect(find.text('Agregar producto'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
