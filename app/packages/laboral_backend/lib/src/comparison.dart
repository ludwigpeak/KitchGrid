import 'dart:convert';
import 'contracts.dart';
import 'decimal.dart';

const comparisonKeys = [
  'role',
  'functions',
  'level',
  'location',
  'company',
  'schedule',
  'basis',
  'compensation'
];
List<Json> importObservations(String text, String format) {
  if (format == 'JSON') {
    final a = jsonDecode(text);
    if (a is! List) invalid('Importación JSON requiere lista');
    return a.map((x) => object(x, 'observación')).toList();
  }
  if (format != 'CSV') invalid('Formato CSV/JSON requerido');
  final rows = <List<String>>[], row = <String>[];
  var cell = StringBuffer(), quoted = false, closed = false;
  for (var n = 0; n < text.length; n++) {
    final c = text[n];
    if (closed && c != ',' && c != '\n' && c != '\r')
      invalid('CSV: texto después de comilla de cierre');
    if (c == '"') {
      if (quoted && n + 1 < text.length && text[n + 1] == '"') {
        cell.write('"');
        n++;
      } else if (!quoted && cell.isNotEmpty)
        invalid('CSV: comilla dentro de campo');
      else {
        closed = quoted;
        quoted = !quoted;
      }
    } else if (!quoted && (c == ',' || c == '\n')) {
      row.add(cell.toString().replaceAll(RegExp(r'\r$'), ''));
      cell = StringBuffer();
      closed = false;
      if (c == '\n') {
        rows.add(List.of(row));
        row.clear();
      }
    } else
      cell.write(c);
  }
  if (quoted) invalid('CSV: comillas sin cierre');
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString().replaceAll(RegExp(r'\r$'), ''));
    rows.add(List.of(row));
  }
  if (rows.isEmpty) return [];
  final header = rows.removeAt(0);
  if (header.toSet().length != header.length)
    invalid('CSV: columnas duplicadas');
  return rows.where((r) => r.any((x) => x.isNotEmpty)).map((r) {
    if (r.length != header.length) invalid('CSV: número de columnas inválido');
    return <String, dynamic>{
      for (var j = 0; j < header.length; j++) header[j]: r[j]
    };
  }).toList();
}

Json compareSalaries(Json i) {
  final query = object(i['query'], 'query');
  for (final k in comparisonKeys) {
    if (query[k] is! String || (query[k] as String).isEmpty)
      missing('query.$k');
  }
  if (!['GROSS', 'NET'].contains(query['basis']) ||
      !['BASE', 'TOTAL'].contains(query['compensation']))
    invalid('basis/compensation inválida');
  final since = date(i['since']), until = date(i['until']);
  if (since.isAfter(until)) invalid('Ventana de evidencia invertida');
  final rows = i['content'] == null
      ? (i['observations'] as List? ?? [])
          .map((x) => object(x, 'observación'))
          .toList()
      : importObservations(i['content'], i['format']);
  final accepted = <Json>[], excluded = <Json>[], ranges = <Json>[];
  final ids = <String>{};
  final identities = <String>{};
  for (final r in rows) {
    for (final k in [
      ...comparisonKeys,
      'id',
      'source',
      'url',
      'observedAt',
      'publishedAt',
      'currency',
      'period',
      'evidenceType'
    ]) {
      if (r[k] is! String || (r[k] as String).isEmpty)
        invalid('observación requiere $k');
    }
    if (!ids.add(r['id'])) invalid('Observación duplicada: ${r['id']}');
    final url = Uri.tryParse(r['url']);
    if (url == null ||
        !['https', 'http'].contains(url.scheme) ||
        url.host.isEmpty) invalid('URL de fuente inválida');
    final observed = date(r['observedAt']), published = date(r['publishedAt']);
    if (published.isAfter(observed))
      invalid('Publicación posterior a observación');
    final identity = jsonEncode([
      url.replace(fragment: '').toString(),
      r['publishedAt'],
      for (final k in comparisonKeys) r[k],
      r['currency'],
      r['period'],
      r['amount'],
      r['low'],
      r['high']
    ]);
    var reason = '';
    if (r['evidenceType'] != 'OBSERVED')
      reason = 'Oferta, fixture o evidencia sin salario observado';
    else if (r['currency'] != 'MXN' || r['period'] != 'MONTHLY')
      reason = 'Sin conversión verificada de moneda/periodo';
    else if (comparisonKeys.any((k) => r[k] != query[k]))
      reason = 'Contexto salarial distinto';
    else if (observed.isBefore(since) || observed.isAfter(until))
      reason = 'Fuera de ventana de evidencia';
    if (reason.isNotEmpty) {
      excluded.add({'id': r['id'], 'reason': reason});
      continue;
    }
    if (!identities.add(identity)) {
      excluded.add({
        'id': r['id'],
        'reason': 'Observación repetida con otro identificador'
      });
      continue;
    }
    if (r['amount'] == null || r['amount'] == '') {
      final low = Dec.parse(r['low']), high = Dec.parse(r['high']);
      if (low <= Dec.zero || high < low) invalid('Rango salarial inválido');
      ranges.add({
        ...r,
        'midpoint': ((low + high) / Dec.i(2)).fixed(),
        'midpointLabel': 'DERIVED_RANGE_MIDPOINT_NOT_OBSERVED'
      });
    } else {
      if (r['low'] != null && r['low'] != '' ||
          r['high'] != null && r['high'] != '')
        invalid('Importe observado y rango contradictorios');
      if (Dec.parse(r['amount']) <= Dec.zero) invalid('Importe no positivo');
      accepted.add(r);
    }
  }
  accepted
      .sort((a, b) => Dec.parse(a['amount']).compareTo(Dec.parse(b['amount'])));
  final n = accepted.length;
  Dec? median;
  if (n >= 3)
    median = n.isOdd
        ? Dec.parse(accepted[n ~/ 2]['amount'])
        : (Dec.parse(accepted[n ~/ 2 - 1]['amount']) +
                Dec.parse(accepted[n ~/ 2]['amount'])) /
            Dec.i(2);
  return outcome(median == null ? Status.insufficientData : Status.calculated,
      values: {
        'median': median?.fixed(),
        'sampleSize': n,
        'currency': 'MXN',
        'period': 'MONTHLY',
        'window': {'since': iso(since), 'until': iso(until)},
        'observations': accepted,
        'ranges': ranges,
        'excluded': excluded
      },
      assumptions: [
        'Política estadística: mínimo tres observaciones puntuales comparables; no implica representatividad del mercado.',
        'Fuentes importadas por usuario, sin autenticación externa automática. Bruto/neto y base/total nunca se mezclan.'
      ],
      missingData: [
        if (median == null) 'Al menos tres observaciones puntuales comparables.'
      ]);
}
