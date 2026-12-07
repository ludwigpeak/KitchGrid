# Verificación del incremento 1 — Android 0.0.1

Estado: primer incremento de desarrollo, no MVP terminado.

- Build Android: BUILD SUCCESSFUL, 115 tareas, 1 min 33 s.
- Paquete: mx.recetascosteos.recetas_costeos_mx; versión 0.0.1; versionCode 1.
- Android: API mínima 26, target y compile 36; arm64-v8a, armeabi-v7a, x86_64.
- Firma de desarrollo: apksigner verifica correctamente, esquema v2, un firmante.
- Análisis Dart final: sin incidencias en lib, test y tool.
- 22 checks directos de dominio y 3 del motor laboral aprobados.
- Recorrido UI autónomo con Flutter engine aprobado: Inicio, Productos y formulario. Sin errores Flutter.
- No se probó instalación, SQLite o selectores de archivos en un teléfono Android.
- Las suites estándar de widgets siguen limitadas por loopback; no se presentan como aprobadas.

## Problema resuelto

El error de permisos con /workspace fue transitorio y el ejecutor volvió a funcionar. La ruta de CMake 3.22.1 estaba en un segundo SDK ya instalado y se configuró en el proyecto nuevo. Gradle sin daemon, Kotlin en proceso y javac explícito permitieron compilar pese a la restricción de conexiones locales del entorno.

## Qué incluye y qué falta

El código inicial incluye catálogo manual, recetas/subrecetas, motor exacto, compras, ventas, gastos fijos mensuales, presupuesto de personal, equilibrio por mezcla, SQLite, respaldos y PDF. AdMob usa ID de prueba, sin formato comercial activo. Cliente HTTPS de traducción preparado, sin servicio Google Cloud configurado; la interfaz propia permanece en español. Nómina fiscal guiada, cargos patronales automáticos, gastos mixtos, CSV, catálogo de tiendas e integración completa están pendientes y conservan casillas abiertas.

La carpeta de Interpretando Ando no se movió ni modificó. El backend laboral original tampoco se modificó: se incluyó copia 0.2.1 verificada por hashes.

Ver CHECKLIST.md y ESTADO_DESARROLLO.md dentro del proyecto para continuar. No se publica en Play ni se declara cierre funcional por tener un APK.
