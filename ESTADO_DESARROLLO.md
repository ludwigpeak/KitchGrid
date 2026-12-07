# Estado de desarrollo — 0.0.1

## Incremento 1, 2026-12-07

Plataforma confirmada: Android. La ubicación es configuración de cada cliente, no un dato único fijado durante desarrollo. Proyecto nuevo en `app/`, independiente de Interpretando Ando. Su configuración se consultó en lectura; no se movieron ni editaron sus archivos.

## Matriz de avance

| Área / IDs | Estado de este incremento | Pendiente para cerrar |
| --- | --- | --- |
| CFG-01 | Android confirmado; Flutter seleccionado e instalado | Verificación final de compilación |
| CAT-01/02 | Alta/edición de una presentación, búsqueda y precios históricos escritas | Archivo, relación de varias presentaciones con ingrediente único, prueba real |
| CAT-03/04 | Conversión masa/volumen/conteo y rendimiento en motor probados | Equivalencias específicas y campo drenado en UI |
| PRE-01/02/03/04 | Fuente/fecha y precio activo; ausente no equivale a cero | Selector histórico, alerta de edad, sucursal/canal configurables completos |
| PRE-05 / SEM | Sin catálogo de tiendas importado | Promociones, multipaquetes con validación de enteros, catálogo curado |
| REC-01/02/03/04 | Formularios, líneas dinámicas, subrecetas y ciclos en motor | Duplicar/archivar, borradores y verificación en dispositivo |
| COS-01/02/03/05/07 | Reglas de motor comprobadas con casos directos | Prueba integral de UI, selección de política fiscal de compra |
| COS-04/06/08 | Objetivo de costo y líquidos mediante recetas | Recargo/margen, pantalla de copeo, aviso de recetas afectadas |
| COM-01 / HIS-01 | Motor de compras probado; snapshots independientes | Recorrido real, reabrir/revisar/exportar snapshots desde historial |
| EQ-01/02/03/04/05/06/07/08 | Fijos mensuales, ventas y mezcla por unidades; motor probado | Mixtos/escalonados, asignación por producto, capacidad, escenarios y seguimiento diario completos |
| NOM-01/02/06/08 | Presupuesto mensual por puesto/persona escrito | Plantillas/plazas completas, frecuencias, fechas y periodos |
| NOM-03/04/07 | Motor 0.2.1 copiado sin cambios; adaptador; tres comprobaciones directas | Formulario fiscal, integración de resultados y pruebas ampliadas |
| NOM-05 | Captura de cargas documentadas para presupuesto | Cálculo patronal e impuesto estatal por jurisdicción |
| NOM-09 / DAT-01/02 | SQLite transaccional y respaldo/restore escritos | Pruebas Android, migraciones, protección adicional y recuperación |
| IMP-01 / EXP-01 | Exportación PDF escrita | CSV y prueba de PDF/archivos en Android |
| UX-01/02/03 | Cinco secciones y formularios guiados escritos | Revisión visual, accesibilidad y prueba con usuario |
| ADS-01 | SDK y App ID de prueba configurados | Formato, consentimiento, pruebas y configuración comercial |
| LNG-01/02 | Localización Material y cliente HTTPS de traducción | Textos propios multilingües, servicio Google Cloud, credenciales seguras y límites |
| QA / REL | Verificaciones de dominio y análisis estático | Ver bloques de verificación y bloqueo abajo |

Ningún área parcial se marca como completada en el checklist maestro. Los 32 escenarios del plan no equivalen a las comprobaciones ejecutadas en este incremento.

## Verificación ejecutada

- Resolución offline de 37 dependencias: completada; incluye AdMob 9.2.0 y HTTP 1.6.0.
- Análisis Dart de lib/test/tool: sin incidencias después de corregir conflicto de nombre Row e imports sin uso.
- 22 comprobaciones directas de dominio: aprobadas (costeo, unidades, merma, subrecetas, compras, mezclas y validación).
- 3 comprobaciones directas del motor laboral: aprobadas (fixture ordinario, deducciones desconocidas, fecha 2027 fuera de catálogo).
- No se ejecutaron las 463 pruebas históricas completas del backend en esta sesión.
- Pruebas de widgets: bloqueadas antes de cargar suites por SocketException 10057 al conectar a 127.0.0.1. No aprobadas.

## Bloqueos y tratamiento

| Problema | Diagnóstico | Acción |
| --- | --- | --- |
| Flutter instalado sin permiso de escritura para lockfile | Restricción del entorno de ejecución, no ausencia de SDK | Copia de trabajo aislada; no se cambia la instalación original |
| Cache con rutas Windows largas | Copia inicial incompleta | Copia usando rutas extendidas y cache temporal separada |
| Flutter widgets y daemon Gradle sin conexión loopback | Socket local restringido | Dominio ejecutado directamente; intento de Gradle en proceso único |
| Traducción real | Sin servicio Google Cloud configurado | Cliente informa el faltante; no hay credenciales en APK ni traducción simulada |
| Nómina patronal/ISN | Backend anterior no implementa cobertura integral | Presupuesto informado explícito; no duplicar bruto y retenciones; módulo fiscal sigue pendiente |

El requisito bloqueado se conserva abierto. No se eliminaron controles ni se presentó un resultado no probado como terminado. El siguiente cierre requiere resolver compilación y pruebas Android; después continuar con las funciones parciales en orden del checklist.

## Revisión y desbloqueo confirmados

El ejecutor volvió a funcionar en el workspace Windows correcto. El error de ruta Linux fue transitorio de la sesión; no requería cambiar de equipo. Una comprobación independiente de socket local siguió devolviendo WinError 10013, por lo que se mantiene la alternativa de compilación sin daemon/worker de socket.

Se configuró cmake.dir en el local.properties exclusivo del proyecto nuevo hacia el CMake 3.22.1 ya instalado en la segunda ruta SDK. El build final terminó BUILD SUCCESSFUL: 115 tareas, 47 ejecutadas y 68 reutilizadas, en 1 min 33 s.

APK debug generado: paquete mx.recetascosteos.recetas_costeos_mx, versionName 0.0.1, versionCode 1; API mínima 26, target/compile 36; arm64-v8a, armeabi-v7a y x86_64. Pendiente prueba en teléfono Android; no se cierra el checklist completo por compilar.

Prueba autónoma con Flutter engine, sin transporte WebSocket: Inicio → Productos → formulario de producto, aprobada sin errores Flutter. No sustituye las suites completas de widgets ni prueba SQLite en Android. Análisis final de lib/test/tool sin incidencias. Copia laboral verificada de nuevo contra todos los hashes de su manifiesto.

## Nombre KitchGrid aplicado

Build de nombre actualizado: BUILD SUCCESSFUL en 1 min 7 s; 115 tareas. Nombre KitchGrid en interfaz, Android y documentación. Versión 0.0.1.
