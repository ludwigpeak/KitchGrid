# Bit�cora del proyecto

## 2026-12-07 - Especificaci�n inicial

- Solicitud: preparar checklist, alcance, README, �rbol de decisi�n, log y documentaci�n general.
- Se document� el motor basado en la revisi�n de f�rmulas de dos hojas enlazadas; referencias y limitaciones en REFERENCIAS.md.
- Se separaron ingredientes, presentaciones, rendimientos y precios hist�ricos.
- Se definieron subrecetas, copeo, cotizaciones, compras y validaci�n de faltantes.
- Se especificaron 20 escenarios de aceptaci�n; no ejecutados contra software.
- Se registraron decisiones propuestas y pendientes bloqueantes.
- Estado: documentaci�n creada; app, base poblada, importadores y conectores no implementados.

## Plantilla de entrada

- Fecha y versi�n:
- Objetivo:
- Cambios y motivo:
- Requisitos/decisiones afectados:
- Verificaci�n y evidencia:
- Limitaciones o bloqueo:
- Siguiente paso:

No registrar secretos, contrase�as o datos completos de tickets. No afirmar pruebas aprobadas sin resultado verificable.

## 2026-12-07 - Ampliaci�n 0.2.0

- Se incorporan las solicitudes de equilibrio por producto/negocio y gastos, personal, n�mina e interfaz intuitiva.
- Inspecci�n est�tica de backend original 0.2.0 y copia corregida 0.2.1 en mi_sueldo_mx/packages/laboral_backend. Revisados manifiestos, README, contrato original, informe hist�rico de auditor�a y c�digo de entrada/n�mina.
- Se identifican ISR/cuotas obreras/neto reutilizables bajo contrato, sin costo patronal integral ni impuesto estatal implementados.
- Las 463 pruebas provienen de la auditor�a hist�rica, no de una ejecuci�n actual. No se modifica el backend.
- Se a�aden 12 casos de aceptaci�n; 32 especificados en total, no ejecutados contra la app.
- Versi�n previa se conserva; paquete 0.2.0 sustituye el alcance documental inicial. Verificaci�n documental: enlaces locales y estructura ZIP; no equivale a validaci�n fiscal o funcional.

## 2026-12-07 - Versi�n inicial corregida por el usuario

La versi�n del proyecto es 0.0.1. Las etiquetas documentales previas 0.1.0/0.2.0 fueron borradores, no versiones publicadas de la app. Se consolid� el checklist completo. La versi�n 0.2.1 del backend laboral conserva su numeraci�n independiente.

## 2026-12-07 - Inicio Android 0.0.1

- Creado app/ con paquete Android independiente; Interpretando Ando se consult� en lectura y no se modific�.
- Implementado primer motor y pantallas de cat�logo, recetas, gastos fijos, equipo/presupuesto, ventas y equilibrio.
- Incluido motor laboral corregido 0.2.1 sin alterar su c�digo; hashes preservados.
- A�adidas dependencias google_mobile_ads 9.2.0, http 1.6.0 y flutter_localizations. IDs AdMob de prueba; API de traducci�n pendiente de endpoint seguro.
- Ubicaci�n configurable por cada cliente, seg�n aclaraci�n del usuario.
- 25 checks directos aprobados; an�lisis Dart sin incidencias. Pruebas Flutter bloqueadas por SocketException loopback. Compilaci�n Android en verificaci�n; resultado se a�adir� al informe.
- Checklist no cerrado; no hay validaci�n integral de la app.

## 2026-12-07 - Compilaci�n desbloqueada

Ejecutor restablecido en Windows. Se indic� CMake existente mediante local.properties del proyecto nuevo; Gradle en proceso �nico y javac expl�cito permitieron compilar con AdMob sin eliminar dependencias. BUILD SUCCESSFUL, APK debug 0.0.1+1. An�lisis sin incidencias, 25 checks directos previos y recorrido UI aut�nomo aprobado. Prueba en Android y funcionalidades parciales permanecen abiertas. Interpretando Ando no fue modificado.

## 2026-12-07 - Nombre KitchGrid

Aplicado nombre confirmado a t�tulo de app, encabezado, etiqueta Android, respaldo y documentaci�n. Versi�n 0.0.1.

## Demo ficticia Provenza para tableta

Usuario autoriz� datos ficticios basados en estructura de Provenza 2.1. Generados 12 productos, 4 recetas, 8 gastos, 2 puestos y 3 ventas. Validaci�n con motor Dart aprobada; mezcla sin duplicados y preservaci�n comprobadas en prueba local SQLite. ADB no pudo iniciar/comunicarse con su servidor desde el ejecutor; no se confirma carga en tableta. Cargador con respaldo listo para terminal normal.

## 2026-12-07 - Identificador de Play Console

Cambiado applicationId a com.KitchGrid.app conforme al error de la ficha existente. Namespace interno conservado y MainActivity declarada con nombre completo. Cargador demo actualizado al nuevo paquete. La instalaci�n anterior con identificador mx.recetascosteos.recetas_costeos_mx conserva sus datos por separado; respaldar y restaurar para transferirlos. No se afirma validaci�n por Play Console.


## 2026-12-07 - Preparaci�n GitHub y privacidad

README actualizado a implementaci�n real, pol�tica de privacidad con correo autorizado y copia HTML est�tica. Pol�tica incorporada como asset accesible desde men�. Excluidos de Git claves, contrase�as, respaldos del dispositivo, bases SQLite y artefactos generados. Incluidos wrapper Gradle, demo ficticia, pruebas, documentaci�n y capturas. Repositorio destino privado: ludwigpeak/KitchGrid; URL p�blica de privacidad pendiente de alojamiento.


El usuario hizo p�blico el repositorio durante la preparaci�n; visibilidad p�blica confirmada por GitHub antes de subir. Se mantiene pendiente la activaci�n de alojamiento est�tico independiente.


## 2026-12-07 - Notas para la pr�xima versi�n

Registrada solicitud de AdMob comercial, banner superior en Inicio, intersticiales de video en transiciones y compra integrada para quitar anuncios. A�adidos PROXIMA_VERSION.md y requisitos MON-01 a MON-07 al checklist. Precio, frecuencia e identificadores pendientes. No se cambia versi�n, compilaci�n ni comportamiento de la app en este incremento documental.

