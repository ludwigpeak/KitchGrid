# Bitácora del proyecto

## 2026-12-07 — Especificación inicial

- Solicitud: preparar checklist, alcance, README, árbol de decisión, log y documentación general.
- Se documentó el motor basado en la revisión de fórmulas de dos hojas enlazadas; referencias y limitaciones en REFERENCIAS.md.
- Se separaron ingredientes, presentaciones, rendimientos y precios históricos.
- Se definieron subrecetas, copeo, cotizaciones, compras y validación de faltantes.
- Se especificaron 20 escenarios de aceptación; no ejecutados contra software.
- Se registraron decisiones propuestas y pendientes bloqueantes.
- Estado: documentación creada; app, base poblada, importadores y conectores no implementados.

## Plantilla de entrada

- Fecha y versión:
- Objetivo:
- Cambios y motivo:
- Requisitos/decisiones afectados:
- Verificación y evidencia:
- Limitaciones o bloqueo:
- Siguiente paso:

No registrar secretos, contraseñas o datos completos de tickets. No afirmar pruebas aprobadas sin resultado verificable.

## 2026-12-07 — Ampliación 0.2.0

- Se incorporan las solicitudes de equilibrio por producto/negocio y gastos, personal, nómina e interfaz intuitiva.
- Inspección estática de backend original 0.2.0 y copia corregida 0.2.1 en mi_sueldo_mx/packages/laboral_backend. Revisados manifiestos, README, contrato original, informe histórico de auditoría y código de entrada/nómina.
- Se identifican ISR/cuotas obreras/neto reutilizables bajo contrato, sin costo patronal integral ni impuesto estatal implementados.
- Las 463 pruebas provienen de la auditoría histórica, no de una ejecución actual. No se modifica el backend.
- Se añaden 12 casos de aceptación; 32 especificados en total, no ejecutados contra la app.
- Versión previa se conserva; paquete 0.2.0 sustituye el alcance documental inicial. Verificación documental: enlaces locales y estructura ZIP; no equivale a validación fiscal o funcional.

## 2026-12-07 — Versión inicial corregida por el usuario

La versión del proyecto es 0.0.1. Las etiquetas documentales previas 0.1.0/0.2.0 fueron borradores, no versiones publicadas de la app. Se consolidó el checklist completo. La versión 0.2.1 del backend laboral conserva su numeración independiente.

## 2026-12-07 — Inicio Android 0.0.1

- Creado app/ con paquete Android independiente; Interpretando Ando se consultó en lectura y no se modificó.
- Implementado primer motor y pantallas de catálogo, recetas, gastos fijos, equipo/presupuesto, ventas y equilibrio.
- Incluido motor laboral corregido 0.2.1 sin alterar su código; hashes preservados.
- Añadidas dependencias google_mobile_ads 9.2.0, http 1.6.0 y flutter_localizations. IDs AdMob de prueba; API de traducción pendiente de endpoint seguro.
- Ubicación configurable por cada cliente, según aclaración del usuario.
- 25 checks directos aprobados; análisis Dart sin incidencias. Pruebas Flutter bloqueadas por SocketException loopback. Compilación Android en verificación; resultado se añadirá al informe.
- Checklist no cerrado; no hay validación integral de la app.

## 2026-12-07 — Compilación desbloqueada

Ejecutor restablecido en Windows. Se indicó CMake existente mediante local.properties del proyecto nuevo; Gradle en proceso único y javac explícito permitieron compilar con AdMob sin eliminar dependencias. BUILD SUCCESSFUL, APK debug 0.0.1+1. Análisis sin incidencias, 25 checks directos previos y recorrido UI autónomo aprobado. Prueba en Android y funcionalidades parciales permanecen abiertas. Interpretando Ando no fue modificado.

## 2026-12-07 — Nombre KitchGrid

Aplicado nombre confirmado a título de app, encabezado, etiqueta Android, respaldo y documentación. Versión 0.0.1.

## Demo ficticia Provenza para tableta

Usuario autorizó datos ficticios basados en estructura de Provenza 2.1. Generados 12 productos, 4 recetas, 8 gastos, 2 puestos y 3 ventas. Validación con motor Dart aprobada; mezcla sin duplicados y preservación comprobadas en prueba local SQLite. ADB no pudo iniciar/comunicarse con su servidor desde el ejecutor; no se confirma carga en tableta. Cargador con respaldo listo para terminal normal.

## 2026-12-07 - Identificador de Play Console

Cambiado applicationId a com.KitchGrid.app conforme al error de la ficha existente. Namespace interno conservado y MainActivity declarada con nombre completo. Cargador demo actualizado al nuevo paquete. La instalación anterior con identificador mx.recetascosteos.recetas_costeos_mx conserva sus datos por separado; respaldar y restaurar para transferirlos. No se afirma validación por Play Console.


## 2026-12-07 - Preparación GitHub y privacidad

README actualizado a implementación real, política de privacidad con correo autorizado y copia HTML estática. Política incorporada como asset accesible desde menú. Excluidos de Git claves, contraseñas, respaldos del dispositivo, bases SQLite y artefactos generados. Incluidos wrapper Gradle, demo ficticia, pruebas, documentación y capturas. Repositorio destino privado: ludwigpeak/KitchGrid; URL pública de privacidad pendiente de alojamiento.


El usuario hizo público el repositorio durante la preparación; visibilidad pública confirmada por GitHub antes de subir. Se mantiene pendiente la activación de alojamiento estático independiente.

