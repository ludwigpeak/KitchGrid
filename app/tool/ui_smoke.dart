// Standalone Flutter engine smoke check: no WebSocket test transport.
import 'dart:io';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';
import '../lib/store.dart';

Future<void> main() async {
  print('UI smoke starting');
  final keepAlive=Timer.periodic(const Duration(milliseconds:100),(_){});
  Timer(const Duration(seconds:30),(){print('FAIL UI timeout');exit(2);});
  final binding=WidgetsFlutterBinding.ensureInitialized();
  final errors=<FlutterErrorDetails>[];
  FlutterError.onError=errors.add;
  final store=AppStore();
  final boundary=GlobalKey();
  runApp(RepaintBoundary(key:boundary,child:MaterialApp(
    theme:ThemeData(useMaterial3:true,colorSchemeSeed:const Color(0xff145638)),
    home:Home(store:store))));
  final controller=LiveWidgetController(binding);
  await controller.pumpAndSettle();
  if(find.text('Tu negocio, en números').evaluate().length!=1) throw StateError('Dashboard missing');
  await controller.tap(find.text('Productos'));
  await controller.pumpAndSettle();
  if(find.text('Agregar producto').evaluate().length!=1) throw StateError('Catalog missing');
  await controller.tap(find.text('Agregar producto'));
  await controller.pumpAndSettle();
  if(find.text('Producto y presentación').evaluate().length!=1) throw StateError('Form missing');
  if(errors.isNotEmpty) throw StateError(errors.map((e)=>e.exceptionAsString()).join('\n'));
  final image=await (boundary.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage();
  final bytes=await image.toByteData(format:ui.ImageByteFormat.png);
  await Directory('build/evidence').create(recursive:true);
  await File('build/evidence/product-form.png').writeAsBytes(bytes!.buffer.asUint8List());
  image.dispose();
  keepAlive.cancel();
  print('PASS standalone UI: dashboard, catalog navigation and product form; no Flutter errors.');
  exit(0);
}
