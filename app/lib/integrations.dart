import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:calculadora_laboral_mexico/calculadora_laboral_mexico.dart'
    as labor;

import 'domain.dart';

class PayrollAdapter {
  static Future<Row> calculate(Row request) async {
    final raw = await rootBundle.loadString('assets/parameters_2026.json');
    return labor.LaborEngine(
      labor.Parameters(Map<String, dynamic>.from(jsonDecode(raw))),
    ).calculate(request);
  }
}

/// The public endpoint is a server adapter, never a Google service-account secret.
class TranslationClient {
  final String endpoint;
  final http.Client client;
  TranslationClient({
    this.endpoint = const String.fromEnvironment('TRANSLATION_ENDPOINT'),
    http.Client? client,
  }) : client = client ?? http.Client();
  Future<String> translate(String text, String target) async {
    require(
      endpoint.isNotEmpty,
      'Traducción pendiente de configurar: falta el servicio seguro de Google Cloud.',
    );
    final uri = Uri.parse(endpoint);
    require(
      uri.scheme == 'https' && uri.userInfo.isEmpty,
      'El servicio de traducción debe usar HTTPS.',
    );
    require(
      text.trim().isNotEmpty && text.length <= 5000,
      'Escribe entre 1 y 5000 caracteres.',
    );
    require(
      RegExp(r'^[a-z]{2}(-[A-Za-z]{2,4})?$').hasMatch(target),
      'Idioma no válido.',
    );
    final response = await client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'text': text, 'target': target}),
        )
        .timeout(const Duration(seconds: 15));
    require(
      response.statusCode == 200,
      'No se pudo traducir. Se conserva el texto original.',
    );
    final body = jsonDecode(response.body);
    require(
      body is Map && body['translation'] is String,
      'Respuesta de traducción no válida.',
    );
    return body['translation'];
  }
}
