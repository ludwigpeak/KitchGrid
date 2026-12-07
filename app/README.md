# KitchGrid — Android 0.0.1

Primer incremento de desarrollo. No es una versión comercial terminada. El checklist maestro está en `../CHECKLIST.md`; avance y bloqueos en `../ESTADO_DESARROLLO.md`.

## Requisitos

Flutter 3.47.6 / Dart 3.13.5 usados durante el desarrollo; Java 17, Android SDK 36, Build Tools 36.0.0 NDK 28.2.13676358 y CMake 3.22.1. Android mínimo API 26. Dependencias Dart fijadas en pubspec.lock.

```powershell
flutter pub get
dart analyze lib test tool
dart tool/domain_checks.dart
dart tool/payroll_checks.dart
flutter test
flutter build apk --debug --target-platform android-arm64
```

Los ejecutores de dominio no requieren servidor local ni dispositivo. Las pruebas de widgets sí requieren que Flutter pueda comunicarse por loopback. La ruta SDK de `android/local.properties` es local y debe configurarse en otra máquina; no se distribuye en el ZIP.

## Funciones escritas en este incremento

- Catálogo manual con presentación y precios históricos.
- Recetas con ingredientes y subrecetas, conversión de unidades compatibles, merma, contingencia, adicionales y precio por objetivo de costo.
- Compras por paquetes con consumido y desembolso separados.
- Registro de ventas y gastos fijos mensuales.
- Presupuesto mensual de personal y conexión única a gastos.
- Equilibrio por mezcla de unidades, cotizaciones históricas y configuración por cliente.
- Persistencia Android mediante SQLite, respaldo JSON, restauración validada y exportación PDF mediante selectores de archivos Android.

La existencia del código no acredita prueba en dispositivo. Consultar estado de compilación y verificaciones en el informe del incremento.

## Límites visibles

Todavía sin importación CSV, archivo/duplicación desde interfaz, densidades específicas, gastos mixtos/escalonados, selector de precio histórico, nómina fiscal guiada, motor patronal ni catálogo comercial verificado. La integración laboral está disponible como adaptador, no como nómina operativa completa. No se precargan datos reales ni ejemplos como si fueran precios de tiendas.

## AdMob e idiomas

`google_mobile_ads` 9.2.0 y `http` 1.6.0 instalados. AdMob usa el App ID oficial de prueba; solo inicialización manual desde el menú, sin formato publicitario activo. IDs reales, consentimiento, ubicación de anuncios siguen pendientes. La política ya está disponible en el menú de la app y en ../PRIVACY_POLICY.md.

`flutter_localizations` incluye traducciones de controles Material. La interfaz propia permanece en español; localización completa pendiente. El cliente de traducción está escrito y exige un endpoint HTTPS seguro mediante `--dart-define=TRANSLATION_ENDPOINT=https://...`. Contrato: petición `{text,target}`, respuesta `{translation}`. No guarda claves privadas, no simula traducciones y nunca envía nómina. Faltan servicio autenticado con cuotas, proyecto Google Cloud y configuración de facturación/API. No se realizó ninguna llamada facturable.

## Datos y seguridad

Sin cuenta ni servidor de negocio; SQLite en almacenamiento privado Android, respaldo automático del sistema desactivado. El respaldo exportado contiene información de personal y requiere confirmación. Cifrado adicional, migraciones futuras y recuperación ante daño requieren pruebas antes del cierre de sus requisitos. No se emiten CFDI ni declaraciones.

## Backend laboral

Copia de `calculadora_laboral_mexico` 0.2.1 con código original conservado y hashes en `assets/backend_manifest.json`. La versión del motor es independiente de la app 0.0.1. El catálogo fiscal habilita 2026; el motor rechaza fechas no soportadas. No se modificaron los proyectos originales ni la carpeta de Interpretando Ando.

## Resultado del primer build

APK debug 0.0.1+1 compilado correctamente. API mínima 26 y destino 36. Se verificó análisis estático y un recorrido UI autónomo; falta prueba en Android. Si CMake está en otro SDK instalado, indicar cmake.dir en android/local.properties. El archivo es local y no se distribuye.
