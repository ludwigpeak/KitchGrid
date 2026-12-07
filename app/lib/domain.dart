import 'dart:convert';

import 'decimal.dart';
export 'decimal.dart';

typedef Row = Map<String, dynamic>;
Dec dec(Object? v) => Dec.parse((v ?? '0').toString());
String money(Object? v) => '\$${dec(v).fixed()}';
int ceilDec(Dec x) => ((x.n + x.d - BigInt.one) ~/ x.d).toInt();
int floorDec(Dec x) => (x.n ~/ x.d).toInt();
String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';
int _sequence = 0;

class RuleError implements Exception {
  final String message;
  RuleError(this.message);
  @override
  String toString() => message;
}

void require(bool ok, String message) {
  if (!ok) throw RuleError(message);
}

void positive(Object? v, String label, {bool zero = false}) {
  try {
    require(
      zero ? dec(v) >= Dec.zero : dec(v) > Dec.zero,
      '$label debe ser ${zero ? 'cero o mayor' : 'mayor que cero'}.',
    );
  } on FormatException {
    throw RuleError(
      '$label requiere un número decimal, sin separadores de miles.',
    );
  }
}

Dec sum(Iterable<Dec> values) => values.fold(Dec.zero, (a, b) => a + b);
const units = ['g', 'kg', 'ml', 'L', 'pieza'];
String dimension(String u) => switch (u) {
  'g' || 'kg' => 'masa',
  'ml' || 'L' => 'volumen',
  'pieza' => 'conteo',
  _ => throw RuleError('Unidad desconocida: $u'),
};
Dec unitFactor(String u) {
  dimension(u);
  return Dec.i(u == 'kg' || u == 'L' ? 1000 : 1);
}

Dec convert(Dec q, String from, String to) {
  require(
    dimension(from) == dimension(to),
    'No se puede convertir $from a $to sin equivalencia específica.',
  );
  return q * unitFactor(from) / unitFactor(to);
}

class CostResult {
  final Dec ingredients, contingency, extra, total, perPortion, suggested;
  final List<Row> lines;
  CostResult(
    this.ingredients,
    this.contingency,
    this.extra,
    this.total,
    this.perPortion,
    this.suggested,
    this.lines,
  );
  Row toJson() => {
    'ingredients': ingredients.fixed(8),
    'contingency': contingency.fixed(8),
    'extra': extra.fixed(8),
    'total': total.fixed(8),
    'perPortion': perPortion.fixed(8),
    'suggested': suggested.fixed(8),
    'lines': lines,
  };
}

class CatalogEngine {
  final List<Row> products, recipes;
  CatalogEngine(this.products, this.recipes);
  Row product(String id) => products.firstWhere(
    (p) => p['id'] == id,
    orElse: () => throw RuleError('Producto no encontrado.'),
  );
  Row recipe(String id) => recipes.firstWhere(
    (r) => r['id'] == id,
    orElse: () => throw RuleError('Receta no encontrada.'),
  );

  Dec productRate(Row p) {
    positive(p['content'], 'Contenido');
    positive(p['packs'], 'Unidades del paquete');
    positive(p['yield'], 'Rendimiento');
    require(dec(p['yield']) <= Dec.one, 'Rendimiento máximo: 100%.');
    final prices = List<Row>.from(p['prices'] ?? []);
    require(prices.isNotEmpty, 'Falta el precio de ${p['name']}.');
    final selected = prices.where((x) => x['id'] == p['priceId']);
    require(selected.length == 1, 'Selecciona un precio para ${p['name']}.');
    final price = selected.single;
    positive(price['amount'], 'Precio', zero: true);
    require(
      dec(price['amount']) > Dec.zero ||
          (price['freeReason'] ?? '').toString().trim().isNotEmpty,
      'Un producto gratuito requiere motivo.',
    );
    final drained = p['drained'];
    final content = drained == null || drained.toString().isEmpty
        ? dec(p['content'])
        : dec(drained);
    positive(content.fixed(12), 'Contenido aprovechable');
    require(
      content <= dec(p['content']),
      'El contenido drenado excede al neto.',
    );
    return dec(price['amount']) /
        (content * dec(p['packs']) * unitFactor(p['unit']) * dec(p['yield']));
  }

  CostResult cost(String id, [Set<String>? ancestors]) {
    final path = {...?ancestors};
    require(!path.contains(id), 'Dependencia circular entre subrecetas.');
    path.add(id);
    final r = recipe(id);
    positive(r['portions'], 'Porciones');
    positive(r['output'], 'Rendimiento del lote');
    positive(r['target'], 'Objetivo de costo');
    require(dec(r['target']) <= Dec.one, 'Objetivo de costo máximo: 100%.');
    positive(r['contingency'], 'Contingencia', zero: true);
    positive(r['extra'], 'Adicionales', zero: true);
    final details = <Row>[];
    final amounts = <Dec>[];
    for (final line in List<Row>.from(r['lines'] ?? [])) {
      positive(line['quantity'], 'Cantidad');
      Dec amount;
      String name;
      if (line['kind'] == 'recipe') {
        final sub = recipe(line['ref']);
        final subCost = cost(sub['id'], path);
        amount =
            convert(dec(line['quantity']), line['unit'], sub['unit']) /
            dec(sub['output']) *
            subCost.total;
        name = sub['name'];
      } else {
        final p = product(line['ref']);
        require(
          dimension(line['unit']) == dimension(p['unit']),
          'Unidad incompatible en ${p['name']}.',
        );
        amount =
            dec(line['quantity']) * unitFactor(line['unit']) * productRate(p);
        name = p['name'];
      }
      amounts.add(amount);
      details.add({...line, 'name': name, 'cost': amount.fixed(8)});
    }
    require(amounts.isNotEmpty, 'Agrega al menos un ingrediente.');
    final ingredients = sum(amounts);
    final contingency = ingredients * dec(r['contingency']);
    final extra = dec(r['extra']);
    final total = ingredients + contingency + extra;
    final per = total / dec(r['portions']);
    return CostResult(
      ingredients,
      contingency,
      extra,
      total,
      per,
      per / dec(r['target']),
      details,
    );
  }

  List<Row> purchases(String id, Dec factor) {
    positive(factor.fixed(12), 'Escala');
    final quantities = <String, Dec>{};
    void expand(String id, Dec f, Set<String> path) {
      require(!path.contains(id), 'Dependencia circular entre subrecetas.');
      final r = recipe(id);
      for (final l in List<Row>.from(r['lines'])) {
        if (l['kind'] == 'recipe') {
          final sub = recipe(l['ref']);
          expand(
            sub['id'],
            f *
                convert(dec(l['quantity']), l['unit'], sub['unit']) /
                dec(sub['output']),
            {...path, id},
          );
        } else {
          final p = product(l['ref']);
          final net = convert(dec(l['quantity']), l['unit'], p['unit']) * f;
          quantities[p['id']] = (quantities[p['id']] ?? Dec.zero) + net;
        }
      }
    }

    cost(id);
    expand(id, factor, {});
    return quantities.entries.map((e) {
      final p = product(e.key);
      final content = dec(p['content']) * dec(p['packs']);
      final drained = p['drained'] == null || p['drained'] == ''
          ? dec(p['content'])
          : dec(p['drained']);
      final usable = drained * dec(p['packs']) * dec(p['yield']);
      final packages = ceilDec(e.value / usable);
      final price = List<Row>.from(p['prices'])
          .firstWhere((x) => x['id'] == p['priceId']);
      final consumed = e.value * productRate(p) * unitFactor(p['unit']);
      return {
        'name': p['name'],
        'unit': p['unit'],
        'net': e.value.fixed(4),
        'gross': (e.value * content / usable).fixed(4),
        'packages': packages,
        'spend': (dec(price['amount']) * Dec.i(packages)).fixed(),
        'consumed': consumed.fixed(),
        'remainingGross':
            (content * Dec.i(packages) - e.value * content / usable).fixed(4),
      };
    }).toList();
  }
}

class BreakEven {
  final Dec contribution, theoretical;
  final int cover, firstProfit, goal;
  BreakEven(Dec price, Dec variable, Dec fixed, Dec utility)
    : contribution = price - variable,
      theoretical = _q(price, variable, fixed),
      cover = ceilDec(_q(price, variable, fixed)),
      firstProfit = floorDec(_q(price, variable, fixed)) + 1,
      goal = ceilDec(_q(price, variable, fixed + utility));
  static Dec _q(Dec p, Dec v, Dec f) {
    require(
      p > Dec.zero && v >= Dec.zero && f >= Dec.zero,
      'Revisa precio y costos.',
    );
    require(
      p > v,
      'El precio no cubre el costo variable; vender más no resuelve la pérdida.',
    );
    return f / (p - v);
  }
}

Row mixPlan(List<Row> rows, Dec fixed, Dec utility, {bool revenueMix = false}) {
  require(rows.isNotEmpty, 'Agrega productos a la mezcla.');
  require(
    fixed >= Dec.zero && utility >= Dec.zero,
    'Gastos y utilidad no pueden ser negativos.',
  );
  final weights = sum(rows.map((r) => dec(r['weight'])));
  require(weights == Dec.one, 'Los porcentajes de mezcla deben sumar 100%.');
  for (final r in rows) {
    positive(r['price'], 'Precio');
    positive(r['variable'], 'Variable', zero: true);
    positive(r['weight'], 'Participación', zero: true);
  }
  final ratio = sum(
    rows.map(
      (r) =>
          dec(r['weight']) *
          (dec(r['price']) - dec(r['variable'])) /
          (revenueMix ? dec(r['price']) : Dec.one),
    ),
  );
  require(ratio > Dec.zero, 'La mezcla no tiene contribución positiva.');
  // Use a whole sales bundle for exact unit proportions. Do not round a loss-making mix blindly.
  BigInt bundle = BigInt.one;
  if (!revenueMix) {
    for (final r in rows) {
      final d = dec(r['weight']).d;
      bundle = bundle ~/ bundle.gcd(d) * d;
    }
  }
  final required = (fixed + utility) / ratio;
  final n = revenueMix
      ? required
      : Dec.i(ceilDec(required / Dec(bundle))) * Dec(bundle);
  final lines = rows.map((r) {
    final q = revenueMix
        ? n * dec(r['weight']) / dec(r['price'])
        : n * dec(r['weight']);
    return {...r, 'units': q.fixed(6)};
  }).toList();
  final sales = sum(lines.map((r) => dec(r['units']) * dec(r['price'])));
  final variable = sum(lines.map((r) => dec(r['units']) * dec(r['variable'])));
  return {
    'lines': lines,
    'sales': sales.fixed(),
    'variable': variable.fixed(),
    'result': (sales - variable - fixed).fixed(),
    'theoretical': required.fixed(6),
    'fractional': revenueMix,
  };
}

Row emptyState() => {
  'schema': 1,
  'revision': 0,
  'settings': {
    'name': '',
    'state': '',
    'city': '',
    'cp': '',
    'days': '25',
    'goal': '0',
    'month': DateTime.now().toIso8601String().substring(0, 7),
    'completeExpenses': false,
  },
  'products': <Row>[],
  'recipes': <Row>[],
  'expenses': <Row>[],
  'employees': <Row>[],
  'sales': <Row>[],
  'quotes': <Row>[],
  'events': <Row>[],
};

Row clone(Row x) => Map<String, dynamic>.from(jsonDecode(jsonEncode(x)));
void validateState(Row s) {
  require(s['schema'] == 1, 'Versión de respaldo no compatible.');
  require(s['settings'] is Map, 'Falta configuración.');
  final ids = <String>{};
  for (final k in [
    'products',
    'recipes',
    'expenses',
    'employees',
    'sales',
    'quotes',
    'events',
  ]) {
    require(s[k] is List, 'Respaldo inválido: $k.');
    for (final r in List<Row>.from(s[k])) {
      require(
        r['id'] is String && (r['id'] as String).isNotEmpty && ids.add(r['id']),
        'Identificador faltante o duplicado.',
      );
    }
  }
  final config = Map<String, dynamic>.from(s['settings']);
  for (final key in ['name', 'state', 'city', 'cp', 'month', 'days', 'goal']) {
    require(config[key] is String, 'Configuración inválida: $key.');
  }
  require(config['completeExpenses'] is bool, 'Falta confirmar gastos.');
  positive(config['days'], 'Días abiertos');
  positive(config['goal'], 'Utilidad objetivo', zero: true);
  final products = List<Row>.from(s['products']);
  final recipes = List<Row>.from(s['recipes']);
  final engine = CatalogEngine(products, recipes);
  for (final p in products) {
    require(p['name'] is String && p['unit'] is String, 'Producto inválido.');
    engine.productRate(p);
  }
  for (final r in recipes) {
    require(r['name'] is String && r['lines'] is List, 'Receta inválida.');
    positive(r['portions'], 'Porciones');
    positive(r['output'], 'Rendimiento');
    positive(r['price'], 'Precio de venta', zero: true);
    positive(r['tax'], 'Impuesto de venta', zero: true);
    if ((r['lines'] as List).isNotEmpty) engine.cost(r['id']);
  }
  for (final e in List<Row>.from(s['expenses'])) {
    require(e['name'] is String && e['month'] is String, 'Gasto inválido.');
    positive(e['amount'], 'Gasto', zero: true);
  }
  for (final e in List<Row>.from(s['employees'])) {
    require(e['name'] is String && e['role'] is String && e['complete'] is bool,
        'Registro de personal inválido.');
    for (final k in ['gross', 'charges', 'provision']) {
      positive(e[k], k, zero: k != 'gross');
    }
  }
  for (final sale in List<Row>.from(s['sales'])) {
    require(sale['date'] is String && DateTime.tryParse(sale['date']) != null,
        'Fecha de venta inválida.');
    positive(sale['quantity'], 'Cantidad vendida');
    positive(sale['price'], 'Precio vendido');
    positive(sale['variable'], 'Costo variable vendido', zero: true);
  }
  for (final q in List<Row>.from(s['quotes'])) {
    require(q['date'] is String && q['recipe'] is Map && q['cost'] is Map,
        'Cotización inválida.');
    positive(q['cost']['perPortion'], 'Costo guardado', zero: true);
  }
}
