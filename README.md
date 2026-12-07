# KitchGrid

Aplicación Android para organizar recetas, calcular costos por porción y estimar cuánto necesitas vender para cubrir los gastos de tu negocio en MXN.

**Versión:** `0.0.1+1` · **Estado:** desarrollo y pruebas · **Paquete:** `com.KitchGrid.app`.

## Funciones implementadas

- Catálogo manual de productos, presentaciones, precios, fuentes e historial.
- Recetas y subrecetas con unidades compatibles, rendimiento, merma, contingencia y costos adicionales.
- Costos por porción, precio sugerido por objetivo de costo y compras por paquetes.
- Ventas, gastos fijos mensuales y presupuesto de personal.
- Punto de equilibrio por mezcla de productos y meta de utilidad operativa.
- Guardado local SQLite, respaldo/restauración JSON y exportación PDF.
- Política de privacidad disponible sin conexión en el menú de la app.

El catálogo es propio. No existe conexión automática con Costco, Sam’s ni otros supermercados. Consulta el [checklist](CHECKLIST.md) para distinguir funciones parciales de requisitos terminados.

## Inicio rápido

Requisitos usados en desarrollo: Flutter 3.47.6 / Dart 3.13.5, Java 17, Android SDK 36, Build Tools 36.0.0, NDK 28.2.13676358 y CMake 3.22.1. Android mínimo: API 26. Configura las rutas locales del SDK en tu equipo; no se incluyen en Git.

```powershell
git clone https://github.com/ludwigpeak/KitchGrid.git
cd KitchGrid/app
flutter pub get
flutter run
```

Empieza por **Productos → Recetas → Negocio y Equipo**. Confirma los gastos y costos de personal antes de interpretar el resultado como utilidad completa. Los cálculos operativos son antes de impuestos sobre utilidad.

## Demo KitchGrid

[demo/kitchgrid-demo.json](demo/kitchgrid-demo.json) incluye 12 productos, 4 recetas, 8 gastos y 2 puestos ficticios. Son datos sintéticos de ejemplo, sin información de un negocio real ni precios vigentes de tiendas. Lee [las instrucciones](demo/LEEME_DEMO.md).

La opción **Restaurar respaldo** sustituye los datos actuales: exporta primero una copia. El cargador opcional de PC `app/tool/configure_device_demo.py` respalda y combina registros por ID; requiere Python, Dart y ADB. Python no es una dependencia de la app Android.

## Compilar

Desde `app/`:

```powershell
flutter build apk --debug
flutter build appbundle --release
```

Para release, crea tu clave de carga y copia `android/key.properties.example` a `android/key.properties` con tus valores. Guarda la clave y contraseñas fuera de Git. El AAB se genera en `app/build/app/outputs/bundle/release/app-release.aab`; el APK debug en `app/build/app/outputs/flutter-apk/app-debug.apk`.

El paquete de publicación es exactamente `com.KitchGrid.app`. La instalación antigua `mx.recetascosteos.recetas_costeos_mx` conserva sus datos por separado: transfiérelos con respaldo/restauración. Cada actualización aceptada en Play requiere un código de versión nuevo, definido después del `+` en `app/pubspec.yaml`.

## Verificación

```powershell
cd app
dart analyze lib test tool
dart tool/domain_checks.dart
dart tool/payroll_checks.dart
flutter test
```

Primer incremento: 22 comprobaciones directas de dominio y 3 del motor laboral aprobadas. Las suites de widgets tuvieron un bloqueo de loopback y no se declaran aprobadas. Un recorrido visual autónomo no sustituye pruebas integrales de Android. Consulta [estado y limitaciones](ESTADO_DESARROLLO.md).

## Integraciones y pendientes

- **Nómina:** motor local 0.2.1, catálogo 2026 y escenarios limitados. No calcula nómina patronal integral ni ISN por estado; no timbra CFDI ni presenta declaraciones.
- **AdMob:** SDK 9.2.0 con App ID de prueba e inicialización manual. No hay anuncios activos. Consentimiento y configuración comercial pendientes.
- **Idiomas:** controles Material localizados, interfaz propia en español. El cliente de traducción requiere un servidor HTTPS seguro con `TRANSLATION_ENDPOINT`; no incluye backend, credenciales ni traducción operativa por defecto.
- **Datos:** sin cuentas ni sincronización del negocio. SQLite privado, sin cifrado adicional propio; respaldos JSON sin cifrar. Respaldo automático Android desactivado.
- **Pendientes:** CSV, catálogo comercial verificado, interfaz multilingüe completa, gastos mixtos/escalonados y requisitos abiertos del checklist.

## Estructura

| Ruta | Contenido |
| --- | --- |
| `app/lib/` | Interfaz, costeo, almacenamiento e integraciones |
| `app/android/` | Android, SQLite y exportación nativa |
| `app/packages/laboral_backend/` | Copia del motor laboral local |
| `app/test/` y `app/tool/` | Pruebas y herramientas |
| `demo/` | Datos ficticios e instrucciones |
| `docs/screenshots/` | Cinco pantallas renderizadas con la demo |
| `docs/privacy.html` | Política preparada para alojamiento estático |

Las capturas provienen del código Flutter con datos ficticios, no de una tableta. El icono propuesto visualmente aún no está integrado; se conservan los recursos launcher existentes.

## Documentación

[Alcance](ALCANCE.md) · [Checklist](CHECKLIST.md) · [Costeo](REGLAS_COSTEO.md) · [Datos](MODELO_DATOS.md) · [Flujos](FLUJOS_Y_DECISIONES.md) · [Arquitectura](ARQUITECTURA.md) · [Catálogo](CATALOGO_Y_PRECIOS.md) · [Equilibrio](EQUILIBRIO_Y_GASTOS.md) · [Personal](PERSONAL_NOMINA_MX.md) · [UX](UX_INTUITIVA.md) · [Aceptación](PRUEBAS_ACEPTACION.md) · [Decisiones](DECISIONES.md) · [Log](LOG.md) · [Cambios](CHANGELOG.md) · [Referencias](REFERENCIAS.md).

## Privacidad y soporte

[Política de privacidad](PRIVACY_POLICY.md). Contacto: **albertorosillo93@gmail.com**.

El repositorio es público. La política puede consultarse en GitHub; para una página estática independiente se incluye `docs/privacy.html`. GitHub Pages requiere activación aparte; no se presupone una URL publicada.
