import 'package:flutter/material.dart' hide Row;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'domain.dart';
import 'store.dart';
import 'integrations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RecipesApp());
}

class RecipesApp extends StatefulWidget {
  const RecipesApp({super.key});
  @override
  State<RecipesApp> createState() => _RecipesAppState();
}

class _RecipesAppState extends State<RecipesApp> {
  final store = AppStore();
  String? error;
  bool ready = false;
  @override
  void initState() {
    super.initState();
    store
        .load()
        .then((_) {
          if (mounted) setState(() => ready = true);
        })
        .catchError((Object e) {
          if (mounted) setState(() => error = e.toString());
        });
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'KitchGrid',
    locale: const Locale('es', 'MX'),
    supportedLocales: const [Locale('es', 'MX'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff145638),
        surface: const Color(0xfffffbf3),
      ),
      scaffoldBackgroundColor: const Color(0xfffffbf3),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(vertical: 6)),
    ),
    home: error != null
        ? Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No se pudo abrir la base. No se sobrescribieron tus datos.\n$error',
                ),
              ),
            ),
          )
        : ready
        ? Home(store: store)
        : const Scaffold(body: Center(child: CircularProgressIndicator())),
  );
}

class Home extends StatefulWidget {
  final AppStore store;
  const Home({super.key, required this.store});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  AppStore get s => widget.store;
  int tab = 0;
  String search = '';
  String get month => s.settings['month'];
  List<Row> active(String key) =>
      s.rows(key).where((r) => r['archived'] != true).toList();
  Future<void> safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) message(e.toString());
    }
  }

  void message(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  Future<bool> confirm(String title, String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ) ??
      false;
  @override
  void initState() {
    super.initState();
    s.addListener(refresh);
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    s.removeListener(refresh);
    super.dispose();
  }

  Widget title(String t, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(subtitle),
      ],
    ),
  );
  Widget note(String t) => Card(
    color: const Color(0xffffe7d6),
    child: Padding(padding: const EdgeInsets.all(14), child: Text(t)),
  );
  Widget stat(String label, String value) => Card(
    child: ListTile(
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
    ),
  );
  Widget action(String t, VoidCallback f, {IconData icon = Icons.add}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: FilledButton.icon(
          onPressed: f,
          icon: Icon(icon),
          label: Text(t),
        ),
      );
  Widget page(List<Widget> children) =>
      ListView(padding: const EdgeInsets.all(20), children: children);

  Dec fixedExpenses() {
    final expenses = active('expenses').where((e) => e['month'] == month);
    final staff = active('employees');
    return sum(expenses.map((e) => dec(e['amount']))) +
        sum(
          staff.map(
            (e) => dec(e['gross']) + dec(e['charges']) + dec(e['provision']),
          ),
        );
  }

  bool get complete =>
      s.settings['completeExpenses'] == true &&
      active('employees').every((e) => e['complete'] == true);
  Row saleTotals() {
    var revenue = Dec.zero, variable = Dec.zero;
    for (final sale
        in s
            .rows('sales')
            .where((r) => r['date'].toString().startsWith(month))) {
      revenue += dec(sale['quantity']) * dec(sale['price']);
      variable += dec(sale['quantity']) * dec(sale['variable']);
    }
    return {
      'sales': revenue.fixed(),
      'variable': variable.fixed(),
      'result': (revenue - variable - fixedExpenses()).fixed(),
    };
  }

  Widget dashboard() {
    final totals = saleTotals();
    final result = dec(totals['result']);
    return page([
      title(
        'Tu negocio, en números',
        '${s.settings['name'] == '' ? 'Configura tu negocio' : s.settings['name']} · $month',
      ),
      note(
        'v0.0.1 · Desarrollo. Datos guardados en este dispositivo. Los cálculos son operativos antes de impuestos sobre utilidad.',
      ),
      if (!complete)
        note(
          'Presupuesto incompleto: confirma tus gastos y costos de personal en Ajustes. No se afirma que el negocio esté en verde.',
        ),
      stat('Ventas registradas', money(totals['sales'])),
      stat('Costo variable vendido', money(totals['variable'])),
      stat('Gastos fijos del periodo', money(fixedExpenses().fixed())),
      stat(
        !complete
            ? 'Resultado parcial'
            : result > Dec.zero
            ? 'Utilidad operativa'
            : result == Dec.zero
            ? 'En equilibrio'
            : 'Pérdida operativa',
        money(totals['result']),
      ),
      action(
        'Registrar venta',
        () => safe(recordSale),
        icon: Icons.point_of_sale,
      ),
      action(
        'Calcular mi meta de ventas',
        () => safe(equilibrium),
        icon: Icons.flag,
      ),
      action('Configurar negocio', () => safe(settings), icon: Icons.settings),
      const SizedBox(height: 12),
      const Text(
        'Empieza por Productos → Recetas → Gastos y Equipo. Los costos faltantes se muestran como pendientes.',
      ),
    ]);
  }

  Widget products() => page([
    title('Productos', 'Ingredientes, presentaciones y precios de compra'),
    TextField(
      decoration: const InputDecoration(
        labelText: 'Buscar producto',
        prefixIcon: Icon(Icons.search),
      ),
      onChanged: (v) => setState(() => search = v),
    ),
    action('Agregar producto', () => safe(() => editProduct())),
    if (active('products').isEmpty)
      note(
        'Agrega tu primer ingrediente con su presentación de compra. No hay precios ficticios precargados.',
      ),
    ...active('products')
        .where(
          (p) =>
              p['name'].toString().toLowerCase().contains(search.toLowerCase()),
        )
        .map((p) {
          String rate;
          try {
            rate =
                '${money(s.engine.productRate(p).fixed())} por ${p['unit'] == 'kg'
                    ? 'g'
                    : p['unit'] == 'L'
                    ? 'ml'
                    : p['unit']} aprovechable';
          } catch (e) {
            rate = e.toString();
          }
          return Card(
            child: ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(p['name']),
              subtitle: Text('${p['brand']} · ${p['supplier']}\n$rate'),
              isThreeLine: true,
              onTap: () => safe(() => editProduct(p)),
              trailing: IconButton(
                icon: const Icon(Icons.history),
                onPressed: () => details(
                  'Historial de precios',
                  List<Row>.from(p['prices'])
                      .map(
                        (r) =>
                            '${r['date']} · ${money(r['amount'])} · ${r['source']}',
                      )
                      .join('\n'),
                ),
              ),
            ),
          );
        }),
  ]);

  Future<void> editProduct([Row? old]) async {
    final p = old == null ? null : clone(old);
    final prices = List<Row>.from(p?['prices'] ?? []);
    final selected = prices.where((x) => x['id'] == p?['priceId']).firstOrNull;
    final values = await fields(
      'Producto y presentación',
      [
        F('name', 'Ingrediente', p?['name'] ?? ''),
        F('brand', 'Marca', p?['brand'] ?? '', required: false),
        F('supplier', 'Tienda o proveedor', p?['supplier'] ?? ''),
        F('unit', 'Unidad de compra', p?['unit'] ?? 'g', options: units),
        F(
          'content',
          'Contenido de cada unidad',
          p?['content'] ?? '',
          number: true,
        ),
        F(
          'packs',
          'Unidades dentro del paquete',
          p?['packs'] ?? '1',
          number: true,
        ),
        F(
          'yieldPercent',
          'Aprovechamiento % (100 si no hay merma)',
          p == null ? '100' : (dec(p['yield']) * Dec.i(100)).fixed(4),
          number: true,
        ),
        F(
          'price',
          'Precio pagado por todo el paquete',
          selected?['amount'] ?? '',
          number: true,
        ),
        F(
          'source',
          'Fuente del precio',
          selected?['source'] ?? 'Compra confirmada',
          options: ['Compra confirmada', 'Referencia de tienda', 'Estimación'],
        ),
        F(
          'date',
          'Fecha del precio AAAA-MM-DD',
          selected?['date'] ??
              DateTime.now().toIso8601String().substring(0, 10),
        ),
        F(
          'freeReason',
          'Motivo si el precio es cero',
          selected?['freeReason'] ?? '',
          required: false,
        ),
      ],
      info: 'El precio corresponde al paquete completo. Mantén la unidad indicada; no conviertas gramos a mililitros sin una equivalencia.',
    );
    if (values == null) return;
    positive(values['price'], 'Precio', zero: true);
    positive(values['content'], 'Contenido');
    positive(values['packs'], 'Unidades');
    positive(values['yieldPercent'], 'Aprovechamiento');
    require(
      dec(values['yieldPercent']) <= Dec.i(100),
      'Aprovechamiento máximo: 100%.',
    );
    require(DateTime.tryParse(values['date']!) != null, 'Fecha no válida.');
    final price = {
      'id': newId(),
      'amount': values['price'],
      'date': values['date'],
      'source': values['source'],
      'freeReason': values['freeReason'],
      'location': s.settings['cp'],
      'channel': 'Captura manual',
    };
    final row = <String, dynamic>{
      ...?p,
      'id': p?['id'] ?? newId(),
      'name': values['name'],
      'brand': values['brand'],
      'supplier': values['supplier'],
      'unit': values['unit'],
      'content': values['content'],
      'packs': values['packs'],
      'yield': (dec(values['yieldPercent']) / Dec.i(100)).fixed(8),
      'priceId': price['id'],
      'prices': [...prices, price],
    };
    CatalogEngine([row], []).productRate(row);
    await s.put('products', row);
  }

  Widget recipes() => page([
    title('Recetas', 'Alimentos, bebidas y subrecetas'),
    action('Nueva receta', () => safe(() => editRecipe())),
    if (active('recipes').isEmpty)
      note(
        'Primero agrega productos. Después crea la receta e indica sus porciones y rendimiento.',
      ),
    ...active('recipes').map((r) {
      String subtitle;
      try {
        subtitle =
            '${r['type']} · ${money(s.engine.cost(r['id']).perPortion.fixed())} por porción';
      } catch (e) {
        subtitle = 'Pendiente: $e';
      }
      return Card(
        child: ListTile(
          title: Text(r['name']),
          subtitle: Text(subtitle),
          leading: const Icon(Icons.restaurant),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => safe(() => recipeDetail(r)),
        ),
      );
    }),
  ]);

  Future<void> editRecipe([Row? old]) async {
    final v = await fields(
      old == null ? 'Nueva receta' : 'Editar receta',
      [
        F('name', 'Nombre', old?['name'] ?? ''),
        F(
          'type',
          'Tipo',
          old?['type'] ?? 'Alimento',
          options: ['Alimento', 'Bebida', 'Subreceta'],
        ),
        F(
          'portions',
          'Porciones del lote',
          old?['portions'] ?? '1',
          number: true,
        ),
        F(
          'output',
          'Rendimiento final del lote',
          old?['output'] ?? '1',
          number: true,
        ),
        F(
          'unit',
          'Unidad del rendimiento',
          old?['unit'] ?? 'pieza',
          options: units,
        ),
        F(
          'contingency',
          'Imprevistos %',
          old == null ? '0' : (dec(old['contingency']) * Dec.i(100)).fixed(),
          number: true,
        ),
        F(
          'extra',
          'Empaques y otros variables por lote',
          old?['extra'] ?? '0',
          number: true,
        ),
        F(
          'target',
          'Objetivo de costo %',
          old == null ? '30' : (dec(old['target']) * Dec.i(100)).fixed(),
          number: true,
        ),
        F(
          'price',
          'Precio de venta por porción sin impuesto',
          old?['price'] ?? '0',
          number: true,
        ),
        F(
          'tax',
          'Impuesto de venta % (configúralo)',
          old == null ? '0' : (dec(old['tax']) * Dec.i(100)).fixed(),
          number: true,
        ),
        F(
          'preparation',
          'Preparación',
          old?['preparation'] ?? '',
          required: false,
          multiline: true,
        ),
      ],
      info: 'Los gastos fijos y sueldos se registran en Negocio y Equipo. Aquí van solo costos variables de producción.',
    );
    if (v == null) return;
    for (final k in ['portions', 'output', 'target']) {
      positive(v[k], k);
    }
    for (final k in ['extra', 'price', 'tax', 'contingency']) {
      positive(v[k], k, zero: true);
    }
    require(dec(v['target']) <= Dec.i(100), 'Objetivo de costo máximo: 100%.');
    await s.put('recipes', {
      'id': old?['id'] ?? newId(),
      'name': v['name'],
      'type': v['type'],
      'portions': v['portions'],
      'output': v['output'],
      'unit': v['unit'],
      'contingency': (dec(v['contingency']) / Dec.i(100)).fixed(8),
      'extra': v['extra'],
      'target': (dec(v['target']) / Dec.i(100)).fixed(8),
      'price': v['price'],
      'tax': (dec(v['tax']) / Dec.i(100)).fixed(8),
      'preparation': v['preparation'],
      'lines': old?['lines'] ?? [],
    });
  }

  Future<void> recipeDetail(Row recipe) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AnimatedBuilder(
          animation: s,
          builder: (ctx, _) {
            final r = s.engine.recipe(recipe['id']);
            CostResult? c;
            String? error;
            try {
              c = s.engine.cost(r['id']);
            } catch (e) {
              error = e.toString();
            }
            final items = List<Row>.from(r['lines']);
            return Scaffold(
              appBar: AppBar(
                title: Text(r['name']),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => safe(() => editRecipe(r)),
                  ),
                ],
              ),
              body: page([
                Text(
                  'Lote: ${r['portions']} porciones · ${r['output']} ${r['unit']}',
                ),
                ...items.indexed.map((entry) {
                  final (i, l) = entry;
                  final name = l['kind'] == 'recipe'
                      ? s.engine.recipe(l['ref'])['name']
                      : s.engine.product(l['ref'])['name'];
                  return Card(
                    child: ListTile(
                      title: Text(name),
                      subtitle: Text('${l['quantity']} ${l['unit']}'),
                      trailing: IconButton(
                        tooltip: 'Quitar ingrediente',
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => safe(() async {
                          if (await confirm(
                            'Quitar ingrediente',
                            '¿Quitar $name de esta receta?',
                          )) {
                            final next = clone(r);
                            next['lines'].removeAt(i);
                            await s.put('recipes', next);
                          }
                        }),
                      ),
                    ),
                  );
                }),
                action(
                  'Agregar ingrediente o subreceta',
                  () => safe(() => addLine(r)),
                ),
                if (error != null) note(error),
                if (c != null) ...[
                  stat('Ingredientes', money(c.ingredients.fixed())),
                  stat('Imprevistos', money(c.contingency.fixed())),
                  stat('Adicionales del lote', money(c.extra.fixed())),
                  stat('Total del lote', money(c.total.fixed())),
                  stat('Costo por porción', money(c.perPortion.fixed())),
                  stat('Sugerido sin impuesto', money(c.suggested.fixed())),
                  stat(
                    'Sugerido con impuesto',
                    money((c.suggested * (Dec.one + dec(r['tax']))).fixed()),
                  ),
                  action(
                    'Guardar cotización',
                    () => safe(() async {
                      await s.put('quotes', {
                        'id': newId(),
                        'date': DateTime.now().toIso8601String(),
                        'recipe': clone(r),
                        'cost': c!.toJson(),
                        'catalog': clone({
                          'products': s.rows('products'),
                          'recipes': s.rows('recipes'),
                        }),
                      });
                      message(
                        'Cotización guardada; sus costos no cambiarán con el catálogo.',
                      );
                    }),
                    icon: Icons.save,
                  ),
                  action(
                    'Lista de compras',
                    () => safe(() async {
                      final v = await fields('Producción', [
                        F('scale', 'Número de lotes', '1', number: true),
                      ]);
                      if (v == null) return;
                      final list = s.engine.purchases(r['id'], dec(v['scale']));
                      await details(
                        'Compras necesarias',
                        list
                            .map(
                              (x) =>
                                  '${x['name']}\n${x['packages']} paquetes · Compra ${money(x['spend'])}\nConsumido ${money(x['consumed'])} · Sobrante ${x['remainingGross']} ${x['unit']}',
                            )
                            .join('\n\n'),
                      );
                    }),
                    icon: Icons.shopping_bag_outlined,
                  ),
                  action(
                    'Exportar costeo PDF',
                    () => safe(() async {
                      await AppStore.channel.invokeMethod('pdf', {
                        'name': 'costeo.pdf',
                        'text':
                            '${r['name']}\n${DateTime.now().toIso8601String()}\n${r['portions']} porciones\n' +
                            c!.lines
                                .map(
                                  (l) =>
                                      '${l['name']} ${l['quantity']} ${l['unit']}: ${money(l['cost'])}',
                                )
                                .join('\n') +
                            '\nTotal lote: ${money(c.total.fixed())}\nPor porción: ${money(c.perPortion.fixed())}\nPrecio sugerido sin impuesto: ${money(c.suggested.fixed())}\n\nPreparación: ${r['preparation']}',
                      });
                    }),
                    icon: Icons.picture_as_pdf,
                  ),
                ],
                Text(r['preparation'] ?? ''),
              ]),
            );
          },
        ),
      ),
    );
  }

  Future<void> addLine(Row r) async {
    final choices = [
      ...active(
        'products',
      ).map((p) => {'key': 'p:${p['id']}', 'label': 'Producto · ${p['name']}'}),
      ...active('recipes')
          .where((x) => x['id'] != r['id'])
          .map(
            (x) => {'key': 'r:${x['id']}', 'label': 'Subreceta · ${x['name']}'},
          ),
    ];
    require(choices.isNotEmpty, 'Agrega un producto primero.');
    final labels = {for (final x in choices) x['key']!: x['label']!};
    final v = await fields('Agregar a receta', [
      F(
        'ref',
        'Ingrediente',
        labels.keys.first,
        options: labels.keys.toList(),
        labels: labels,
      ),
      F('quantity', 'Cantidad neta utilizada', '', number: true),
      F('unit', 'Unidad', 'g', options: units),
    ]);
    if (v == null) return;
    positive(v['quantity'], 'Cantidad');
    final next = clone(r);
    final kind = v['ref']!.startsWith('r:') ? 'recipe' : 'product';
    next['lines'].add({
      'kind': kind,
      'ref': v['ref']!.substring(2),
      'quantity': v['quantity'],
      'unit': v['unit'],
    });
    final engine = CatalogEngine(s.rows('products'), [
      ...s.rows('recipes').where((x) => x['id'] != r['id']),
      next,
    ]);
    engine.cost(r['id']);
    await s.put('recipes', next);
  }

  Widget business() => page([
    title(
      'Negocio',
      'Gastos fijos de $month. Los ingredientes se costean al vender.',
    ),
    stat('Total con personal', money(fixedExpenses().fixed())),
    action('Agregar gasto fijo', () => safe(() => expense())),
    action(
      'Calcular punto de equilibrio',
      () => safe(equilibrium),
      icon: Icons.flag,
    ),
    ...active('expenses')
        .where((e) => e['month'] == month)
        .map(
          (e) => Card(
            child: ListTile(
              title: Text(e['name']),
              subtitle: Text('${e['category']} · Mensual'),
              trailing: Text(money(e['amount'])),
              onTap: () => safe(() => expense(e)),
            ),
          ),
        ),
    note(
      'En esta primera etapa solo se capturan fijos mensuales. Gastos mixtos, escalonados y otras frecuencias siguen pendientes; no los conviertas automáticamente a fijos.',
    ),
    action(
      'Ver cotizaciones guardadas',
      () => details(
        'Historial',
        s
            .rows('quotes')
            .map(
              (q) =>
                  '${q['date']} · ${q['recipe']['name']} · ${money(q['cost']['perPortion'])}/porción',
            )
            .join('\n'),
      ),
      icon: Icons.history,
    ),
  ]);
  Future<void> expense([Row? old]) async {
    final v = await fields(
      'Gasto fijo mensual',
      [
        F('name', 'Concepto', old?['name'] ?? ''),
        F('amount', 'Importe mensual', old?['amount'] ?? '', number: true),
        F(
          'category',
          'Categoría',
          old?['category'] ?? 'Renta',
          options: [
            'Renta',
            'Luz (parte fija)',
            'Agua (parte fija)',
            'Gas (parte fija)',
            'Internet',
            'Limpieza',
            'Administración',
            'Otro',
          ],
        ),
      ],
      info: 'No registres aquí un empleado que ya agregaste en Equipo. Para servicios mixtos, captura solo la parte fija conocida.',
    );
    if (v == null) return;
    positive(v['amount'], 'Importe', zero: true);
    await s.put('expenses', {
      'id': old?['id'] ?? newId(),
      'name': v['name'],
      'amount': v['amount'],
      'category': v['category'],
      'month': month,
      'kind': 'fixed',
    });
  }

  Future<void> recordSale() async {
    final available = active('recipes')
        .where((r) => r['type'] != 'Subreceta')
        .toList();
    require(available.isNotEmpty, 'Crea una receta antes de registrar ventas.');
    final labels = {
      for (final r in available) r['id'] as String: r['name'] as String,
    };
    final v = await fields('Registrar venta', [
      F(
        'recipe',
        'Producto vendido',
        labels.keys.first,
        options: labels.keys.toList(),
        labels: labels,
      ),
      F('quantity', 'Porciones vendidas', '1', number: true),
      F(
        'date',
        'Fecha AAAA-MM-DD',
        DateTime.now().toIso8601String().substring(0, 10),
      ),
    ]);
    if (v == null) return;
    positive(v['quantity'], 'Cantidad');
    require(DateTime.tryParse(v['date']!) != null, 'Fecha no válida.');
    final r = s.engine.recipe(v['recipe']!);
    positive(r['price'], 'Precio de venta configurado en la receta');
    final cost = s.engine.cost(r['id']);
    await s.put('sales', {
      'id': newId(),
      'recipeId': r['id'],
      'name': r['name'],
      'date': v['date'],
      'quantity': v['quantity'],
      'price': r['price'],
      'variable': cost.perPortion.fixed(8),
    });
  }

  Future<void> equilibrium() async {
    final available = active('recipes')
        .where((r) => r['type'] != 'Subreceta')
        .toList();
    require(
      available.isNotEmpty,
      'Crea productos con receta y precio para calcular una meta.',
    );
    final fieldsList = <F>[
      F('goal', 'Utilidad objetivo del mes', s.settings['goal'], number: true),
    ];
    for (final r in available) {
      fieldsList.add(
        F(
          r['id'],
          'Participación en unidades %: ${r['name']}',
          available.length == 1 ? '100' : '0',
          number: true,
        ),
      );
    }
    final v = await fields(
      'Mezcla prevista de ventas',
      fieldsList,
      info:
          'Indica qué porcentaje de unidades venderás de cada producto. Deben sumar 100%. Fijos: ${money(fixedExpenses().fixed())}.',
    );
    if (v == null) return;
    positive(v['goal'], 'Utilidad objetivo', zero: true);
    final rows = available
        .map(
          (r) => {
            'name': r['name'],
            'price': r['price'],
            'variable': s.engine.cost(r['id']).perPortion.fixed(12),
            'weight': (dec(v[r['id']]) / Dec.i(100)).fixed(12),
          },
        )
        .toList();
    final plan = mixPlan(rows, fixedExpenses(), dec(v['goal']));
    final base = mixPlan(rows, fixedExpenses(), Dec.zero);
    await details(
      'Tu meta · $month',
      '${complete ? 'Presupuesto confirmado' : 'PARCIAL: faltan gastos o cargas laborales'}\n\n' +
          'Equilibrio: ${money(base['sales'])} de ventas netas\n' +
          'Meta con utilidad: ${money(plan['sales'])}\nResultado: ${money(plan['result'])}\n\n' +
          List<Row>.from(plan['lines'])
              .map((l) => '${l['name']}: ${dec(l['units']).fixed(0)} unidades')
              .join('\n') +
          '\n\nDías abiertos: ${s.settings['days']}\nAntes de impuestos sobre utilidad. La mezcla se mantiene en lotes enteros; no es una garantía de demanda.',
    );
  }

  Widget employees() => page([
    title('Equipo y nómina', 'Presupuesto mensual de personal'),
    action('Agregar persona o puesto', () => safe(() => employee())),
    ...active('employees').map(
      (e) => Card(
        child: ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(e['name']),
          subtitle: Text(
            '${e['role']} · ${e['complete'] == true ? 'Cargas informadas' : 'Costo patronal parcial'}',
          ),
          trailing: Text(
            money(
              (dec(e['gross']) + dec(e['charges']) + dec(e['provision']))
                  .fixed(),
            ),
          ),
          onTap: () => safe(() => employee(e)),
        ),
      ),
    ),
    note(
      'El costo del equipo se integra una sola vez a los gastos fijos. Bruto y neto son distintos; las retenciones del empleado ya están dentro del bruto.',
    ),
    action(
      'Información del motor laboral',
      () => details(
        'Nómina mexicana',
        'Backend corregido 0.2.1 incluido mediante adaptador. ISR, subsidio y cuotas obreras tienen controles de escenario y vigencia.\n\nEl formulario de cálculo fiscal y las cargas patronales automáticas están pendientes. Esta pantalla permite presupuestar importes informados; no calcula retenciones ni emite CFDI.\n\nEl catálogo incluido cubre 2026. No aplica automáticamente a 2027.',
      ),
      icon: Icons.info_outline,
    ),
  ]);
  Future<void> employee([Row? old]) async {
    final v = await fields(
      'Personal · presupuesto mensual',
      [
        F('name', 'Nombre o alias del puesto', old?['name'] ?? ''),
        F(
          'role',
          'Área',
          old?['role'] ?? 'Cocina',
          options: [
            'Cocina',
            'Servicio',
            'Caja / barra',
            'Limpieza',
            'Administración',
          ],
        ),
        F(
          'gross',
          'Sueldo bruto mensual (antes de descuentos)',
          old?['gross'] ?? '',
          number: true,
        ),
        F(
          'charges',
          'Cargas patronales conocidas por mes',
          old?['charges'] ?? '0',
          number: true,
        ),
        F(
          'provision',
          'Provisiones incrementales por mes',
          old?['provision'] ?? '0',
          number: true,
        ),
        F(
          'source',
          'Fuente de cargas y provisiones',
          old?['source'] ?? '',
          required: false,
        ),
        F(
          'complete',
          '¿Costo patronal completo y confirmado?',
          old?['complete'] == true ? 'Sí' : 'No',
          options: ['No', 'Sí'],
        ),
      ],
      info: 'Presupuesto, no cálculo fiscal. Si no conoces las cargas, deja 0 y confirma No: el total quedará parcial. No añadas ISR o IMSS del trabajador encima del bruto.',
    );
    if (v == null) return;
    for (final k in ['gross', 'charges', 'provision']) {
      positive(v[k], k, zero: k != 'gross');
    }
    require(
      v['complete'] != 'Sí' || v['source']!.isNotEmpty,
      'Indica la fuente de los costos confirmados.',
    );
    await s.put('employees', {
      'id': old?['id'] ?? newId(),
      'name': v['name'],
      'role': v['role'],
      'gross': v['gross'],
      'charges': v['charges'],
      'provision': v['provision'],
      'source': v['source'],
      'complete': v['complete'] == 'Sí',
    });
  }

  Future<void> settings() async {
    final old = s.settings;
    final v = await fields(
      'Tu negocio',
      [
        F('name', 'Nombre del negocio', old['name'], required: false),
        F(
          'state',
          'Estado de México (entidad federativa)',
          old['state'],
          required: false,
        ),
        F('city', 'Ciudad', old['city'], required: false),
        F('cp', 'Código postal', old['cp'], required: false),
        F('month', 'Mes de trabajo AAAA-MM', old['month']),
        F('days', 'Días abiertos en el mes', old['days'], number: true),
        F('goal', 'Utilidad objetivo mensual', old['goal'], number: true),
        F(
          'completeExpenses',
          '¿Ya registraste todos los gastos fijos?',
          old['completeExpenses'] == true ? 'Sí' : 'No',
          options: ['No', 'Sí'],
        ),
      ],
      info: 'Cada cliente elige su ubicación. Sin estado no se habilitará impuesto estatal sobre nómina.',
    );
    if (v == null) return;
    positive(v['days'], 'Días abiertos');
    positive(v['goal'], 'Utilidad', zero: true);
    require(
      RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(v['month']!),
      'Mes no válido.',
    );
    final date = DateTime.parse('${v['month']}-01');
    require(
      dec(v['days']) <= Dec.i(DateTime(date.year, date.month + 1, 0).day),
      'Los días abiertos exceden los del mes.',
    );
    require(
      v['cp']!.isEmpty || RegExp(r'^\d{5}$').hasMatch(v['cp']!),
      'El CP debe tener cinco dígitos.',
    );
    await s.transaction(
      'Configurar negocio',
      (next) => next['settings'] = {
        ...v,
        'completeExpenses': v['completeExpenses'] == 'Sí',
      },
    );
  }

  Future<void> details(String name, String content) async => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(name),
      content: SingleChildScrollView(
        child: SelectableText(
          content.isEmpty ? 'Sin registros todavía.' : content,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );

  Future<Map<String, String>?> fields(
    String name,
    List<F> fields, {
    String? info,
  }) async {
    return Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => Editor(title: name, fields: fields, info: info),
      ),
    );
  }

  Future<void> tools(String value) async {
    if (value == 'privacy') {
      await details(
        'Política de privacidad',
        await rootBundle.loadString('assets/privacy_policy.txt'),
      );
    }
    if (value == 'settings') {
      await settings();
    }
    if (value == 'backup' &&
        await confirm(
          'Respaldar datos',
          'El archivo incluirá sueldos y datos de personal. Guárdalo en un lugar privado.',
        )) {
      await s.backup();
    }
    if (value == 'restore') {
      final next = await s.previewRestore();
      if (next != null &&
          await confirm(
            'Restaurar respaldo',
            'Sustituirá los datos actuales. ¿Ya conservaste un respaldo?',
          )) {
        await s.restore(next);
      }
    }
    if (value == 'translation') {
      final v = await fields(
        'Traducir texto',
        [
          F('text', 'Receta o preparación', '', multiline: true),
          F(
            'target',
            'Idioma destino',
            'en',
            options: ['en', 'es', 'pt', 'fr'],
          ),
        ],
        info: 'Solo se envía el texto que escribas al servicio de traducción; nunca la nómina. Requiere conexión y servicio configurado.',
      );
      if (v != null) {
        await details(
          'Traducción',
          await TranslationClient().translate(v['text']!, v['target']!),
        );
      }
    }
    if (value == 'ads') {
      await MobileAds.instance.initialize();
      await details(
        'AdMob',
        'SDK inicializado con ID de aplicación de prueba. Formato y ubicación de anuncios aún no activados.',
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'KitchGrid',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      actions: [
        PopupMenuButton<String>(
          onSelected: (v) => safe(() => tools(v)),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'settings', child: Text('Configurar negocio')),
            PopupMenuItem(
              value: 'privacy',
              child: Text('Política de privacidad'),
            ),
            PopupMenuItem(value: 'backup', child: Text('Crear respaldo')),
            PopupMenuItem(value: 'restore', child: Text('Restaurar respaldo')),
            PopupMenuItem(value: 'translation', child: Text('Traducir texto')),
            PopupMenuItem(
              value: 'ads',
              child: Text('Comprobar AdMob de prueba'),
            ),
          ],
        ),
      ],
    ),
    body: SafeArea(
      child: [dashboard, recipes, products, business, employees][tab](),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (i) => setState(() => tab = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.restaurant_outlined),
          label: 'Recetas',
        ),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Productos',
        ),
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          label: 'Negocio',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          label: 'Equipo',
        ),
      ],
    ),
  );
}

class F {
  final String key, label, value;
  final bool required, number, multiline;
  final List<String>? options;
  final Map<String, String>? labels;
  F(
    this.key,
    this.label,
    this.value, {
    this.required = true,
    this.number = false,
    this.multiline = false,
    this.options,
    this.labels,
  });
}

class Editor extends StatefulWidget {
  final String title;
  final List<F> fields;
  final String? info;
  const Editor({
    super.key,
    required this.title,
    required this.fields,
    this.info,
  });
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  final key = GlobalKey<FormState>();
  late final controllers = {
    for (final f in widget.fields) f.key: TextEditingController(text: f.value),
  };
  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(
      child: Form(
        key: key,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (widget.info != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(widget.info!),
              ),
            ...widget.fields.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: f.options == null
                    ? TextFormField(
                        controller: controllers[f.key],
                        decoration: InputDecoration(labelText: f.label),
                        maxLines: f.multiline ? 4 : 1,
                        keyboardType: f.number
                            ? const TextInputType.numberWithOptions(
                                decimal: true,
                              )
                            : TextInputType.text,
                        validator: (v) {
                          if (f.required && (v ?? '').trim().isEmpty)
                            return 'Completa este campo';
                          if (f.number) {
                            try {
                              dec(v?.replaceAll(',', '.'));
                            } catch (_) {
                              return 'Usa un número sin separador de miles';
                            }
                          }
                          return null;
                        },
                      )
                    : DropdownButtonFormField<String>(
                        initialValue: controllers[f.key]!.text,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: f.label),
                        items: f.options!
                            .map(
                              (v) => DropdownMenuItem(
                                value: v,
                                child: Text(
                                  f.labels?[v] ?? v,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => controllers[f.key]!.text = v!,
                      ),
              ),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Guardar y continuar'),
              onPressed: () {
                if (key.currentState!.validate())
                  Navigator.pop(context, {
                    for (final f in widget.fields)
                      f.key: f.number
                          ? controllers[f.key]!.text.trim().replaceAll(',', '.')
                          : controllers[f.key]!.text.trim(),
                  });
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
  );
}
