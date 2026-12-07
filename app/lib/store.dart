import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'domain.dart';

class AppStore extends ChangeNotifier {
  static const channel = MethodChannel('mx.recetascosteos/local');
  Row state = emptyState();
  bool busy = false;
  List<Row> rows(String key) => List<Row>.from(state[key]);
  Row get settings => Map<String, dynamic>.from(state['settings']);
  CatalogEngine get engine => CatalogEngine(rows('products'), rows('recipes'));
  Future<void> load() async {
    final raw = await channel.invokeMethod<String>('load');
    if (raw != null) {
      final parsed = Map<String, dynamic>.from(jsonDecode(raw));
      validateState(parsed);
      state = parsed;
    }
    notifyListeners();
  }

  Future<void> transaction(String action, void Function(Row) update) async {
    require(!busy, 'Hay otro cambio guardándose; inténtalo de nuevo.');
    busy = true;
    try {
      final next = clone(state);
      update(next);
      next['events'].add({
        'id': newId(),
        'date': DateTime.now().toIso8601String(),
        'action': action,
      });
      next['revision'] = (state['revision'] as int) + 1;
      validateState(next);
      await channel.invokeMethod('save', {
        'data': jsonEncode(next),
        'expected': state['revision'],
      });
      state = next;
      notifyListeners();
    } finally {
      busy = false;
    }
  }

  Future<void> put(String key, Row value) => transaction('Guardar $key', (s) {
    final list = List<Row>.from(s[key]);
    final i = list.indexWhere((r) => r['id'] == value['id']);
    if (i < 0) {
      list.add(value);
    } else {
      list[i] = value;
    }
    s[key] = list;
  });
  Future<void> backup() async => channel.invokeMethod('export', {
    'name': 'kitchgrid-respaldo.json',
    'mime': 'application/json',
    'text': jsonEncode(state),
  });
  Future<Row?> previewRestore() async {
    final text = await channel.invokeMethod<String>('import');
    if (text == null) return null;
    final result = Map<String, dynamic>.from(jsonDecode(text));
    validateState(result);
    return result;
  }

  Future<void> restore(Row value) => transaction('Restaurar respaldo', (s) {
    final revision = s['revision'];
    s
      ..clear()
      ..addAll(clone(value));
    s['revision'] = revision;
  });
}
