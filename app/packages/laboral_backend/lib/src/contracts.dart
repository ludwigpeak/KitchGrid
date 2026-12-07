typedef Json = Map<String, dynamic>;

enum Status {
  calculated,
  estimated,
  insufficientData,
  unsupportedScenario,
  unsupportedEffectiveDate,
  invalidInput
}

const statusNames = [
  'CALCULATED',
  'ESTIMATED',
  'INSUFFICIENT_DATA',
  'UNSUPPORTED_SCENARIO',
  'UNSUPPORTED_EFFECTIVE_DATE',
  'INVALID_INPUT'
];

class Failure implements Exception {
  final Status status;
  final String message;
  Failure(this.status, this.message);
}

Never invalid(String message) => throw Failure(Status.invalidInput, message);
Never missing(String message) =>
    throw Failure(Status.insufficientData, message);
Never unsupported(String message) =>
    throw Failure(Status.unsupportedScenario, message);
DateTime date(Object? value) {
  if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value))
    invalid('Fecha ISO completa requerida');
  final p = value.split('-').map(int.parse).toList();
  final t = DateTime.utc(p[0], p[1], p[2]);
  if (t.year != p[0] || t.month != p[1] || t.day != p[2])
    invalid('Fecha inexistente');
  return t;
}

String iso(DateTime t) => t.toIso8601String().substring(0, 10);
int integer(Object? x, String key, {int min = 0, int max = 1000000}) {
  if (x is! int || x < min || x > max)
    invalid('$key requiere entero entre $min y $max');
  return x;
}

Json object(Object? x, String key) {
  if (x is! Map<String, dynamic>) invalid('$key requiere objeto');
  return x;
}

/// Unknown is never silently converted to confirmed zero.
Json datum(Object? x, {Object? assumed}) {
  if (x == null)
    return {'state': assumed == null ? 'UNKNOWN' : 'ASSUMED', 'value': assumed};
  final m = object(x, 'dato');
  if (!['CONFIRMED', 'ASSUMED', 'UNKNOWN'].contains(m['state']))
    invalid('Estado de dato inválido');
  if (m['state'] == 'UNKNOWN' && m['value'] != null)
    invalid('UNKNOWN no admite valor');
  if (m['state'] != 'UNKNOWN' && m['value'] == null)
    invalid('Dato conocido requiere valor');
  return m;
}

Json outcome(Status s,
        {Json? values,
        List<String> assumptions = const [],
        List<String> missingData = const [],
        List<String> articles = const [],
        List<dynamic> steps = const [],
        List<String> parameters = const []}) =>
    {
      'status': statusNames[s.index],
      'values': values ?? {},
      'units': 'MXN salvo indicación explícita',
      'assumptions': assumptions,
      'missingData': missingData,
      'articles': articles,
      'steps': steps,
      'parameterVersions': parameters,
      'precision':
          'Exact rational internally; MXN 2 decimals HALF_AWAY_FROM_ZERO',
    };
Json guarded(Json Function() work) {
  try {
    return work();
  } on Failure catch (e) {
    return outcome(e.status, missingData: [e.message]);
  } on FormatException catch (e) {
    return outcome(Status.invalidInput, missingData: [e.message]);
  } on ArgumentError catch (e) {
    return outcome(Status.invalidInput, missingData: [e.message.toString()]);
  } on TypeError {
    return outcome(Status.invalidInput,
        missingData: ['Tipo de entrada inválido']);
  }
}
