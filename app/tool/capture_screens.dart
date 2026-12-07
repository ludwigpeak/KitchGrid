import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/main.dart';
import '../lib/store.dart';

Future<void> main() async {
  final timer = Timer.periodic(const Duration(milliseconds: 100), (_) {});
  Timer(const Duration(seconds: 50), () {
    exit(2);
  });
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Engine test viewport uses a fixed logical resolution.
  final font = FontLoader('MaterialIcons');
  font.addFont(
    Future.value(
      ByteData.sublistView(
        await File('build/unit_test_assets/fonts/MaterialIcons-Regular.otf')
            .readAsBytes(),
      ),
    ),
  );
  await font.load();
  final store = AppStore();
  store.state = Map<String, dynamic>.from(
    jsonDecode(await File('../demo/kitchgrid-demo.json').readAsString()),
  );
  final boundary = GlobalKey();
  runApp(
    RepaintBoundary(
      key: boundary,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff145638),
            surface: const Color(0xfffffbf3),
          ),
          scaffoldBackgroundColor: const Color(0xfffffbf3),
        ),
        home: Home(store: store),
      ),
    ),
  );
  final controller = LiveWidgetController(binding);
  await controller.pumpAndSettle();
  await Directory('build/kitchgrid-capturas').create(recursive: true);
  for (final item in ['Inicio', 'Recetas', 'Productos', 'Negocio', 'Equipo']) {
    if (item != 'Inicio') {
      await controller.tap(find.text(item).last);
      await controller.pumpAndSettle();
    }
    final image =
        await (boundary.currentContext!.findRenderObject()
                as RenderRepaintBoundary)
            .toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('build/kitchgrid-capturas/${item.toLowerCase()}.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
    print('CAPTURE $item');
  }
  timer.cancel();
  exit(0);
}
