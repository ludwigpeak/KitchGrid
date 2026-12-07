# Checklist completo del proyecto - v0.0.1

Estado: desarrollo iniciado. Consultar ESTADO_DESARROLLO.md para distinguir c�digo escrito, verificaci�n y bloqueos. P0 es necesario para costear con seguridad; P1 completa el MVP. Los IDs se conservan durante el desarrollo.

## Documentaci�n

- [x] DOC-01 Alcance y exclusiones del MVP.
- [x] DOC-02 Reglas de c�lculo y ejemplos.
- [x] DOC-03 Modelo de datos y decisiones.
- [x] DOC-04 Flujos, aceptaci�n, bit�cora y referencias.
- [ ] DOC-05 Revisar con el usuario y cerrar decisiones bloqueantes.

## Cat�logo y precios - P0

- [ ] CAT-01 Alta, edici�n, b�squeda y archivo de ingredientes con ID estable.
- [ ] CAT-02 M�ltiples presentaciones y proveedores por ingrediente.
- [ ] CAT-03 Normalizaci�n de kg/g, L/ml y piezas; equivalencias espec�ficas.
- [ ] CAT-04 Contenido drenado y rendimiento sin duplicar merma.
- [ ] PRE-01 Historial fechado con fuente, tienda, CP/sucursal y canal.
- [ ] PRE-02 Producto y precio seleccionado visibles y editables.
- [ ] PRE-03 Distinguir precio real, referencia y estimado; antig�edad visible.
- [ ] PRE-04 Precio faltante nunca equivale a cero.
- [ ] PRE-05 Validaci�n de promociones y contenido de multipaquetes.

## Recetas y c�lculo - P0

- [ ] REC-01 Crear, duplicar, editar y archivar recetas.
- [ ] REC-02 Ingredientes sin l�mite fijo de filas y preparaci�n ordenada.
- [ ] REC-03 Subrecetas anidadas con unidad de rendimiento y sin ciclos.
- [ ] REC-04 Rendimiento del lote y porciones diferenciados.
- [ ] COS-01 Costo por l�nea, lote y porci�n trazable.
- [ ] COS-02 Merma, contingencia y costos adicionales separados.
- [ ] COS-03 Escalado consistente con unidad de cantidad solicitada.
- [ ] COS-04 Porcentaje objetivo de costo, recargo y margen identificados.
- [ ] COS-05 Precio final editable e impuesto configurable.
- [ ] COS-06 Botella, servicio y mezcladores con unidades compatibles.
- [ ] COS-07 Costo incompleto o inv�lido bloquea la cotizaci�n final.
- [ ] COS-08 Actualizar un precio muestra qu� recetas quedan afectadas.

## Uso y entrega - P1

- [ ] UX-01 Inicio con recetas, cat�logo y estado de costos pendientes.
- [ ] UX-02 Formularios en espa�ol, moneda MXN y unidades legibles.
- [ ] UX-03 Mensajes que indican el campo y la correcci�n necesaria.
- [ ] UX-04 Accesibilidad, escalado de texto y navegaci�n por teclado donde aplique.
- [ ] COM-01 Lista de compras consolidada y redondeo por presentaci�n.
- [ ] HIS-01 Guardar cotizaci�n inmutable y generar revisi�n al modificarla.
- [ ] IMP-01 Importar CSV con vista previa, mapeo y reporte de errores.
- [ ] EXP-01 Exportar PDF y CSV sin perder unidades ni fechas.
- [ ] DAT-01 Persistencia local, migraciones y recuperaci�n transaccional.
- [ ] DAT-02 Respaldo y restauraci�n verificados sin duplicaciones.
- [ ] QA-01 Casos de aceptaci�n aprobados y evidencia vinculada.
- [ ] REL-01 Versi�n, manual, limitaciones y paquete de entrega.

## Cat�logo inicial - P1

- [ ] SEM-01 Acordar categor�as y objetivo de cobertura.
- [ ] SEM-02 Registrar procedencia y verificar cada presentaci�n.
- [ ] SEM-03 Distinguir precios de referencia de compras confirmadas.
- [ ] SEM-04 Publicar cobertura real y fechas de actualizaci�n.

## Equilibrio y gastos - P0, ampliaci�n confirmada

- [ ] EQ-01 Gastos por periodo y clasificaci�n fijo/variable/mixto/escalonado.
- [ ] EQ-02 Contribuci�n por producto y costos fijos asignados.
- [ ] EQ-03 Unidades para equilibrio y primera ganancia diferenciadas.
- [ ] EQ-04 Equilibrio total por mezcla de unidades o ingresos.
- [ ] EQ-05 Meta de utilidad, d�as abiertos, capacidad y escenarios.
- [ ] EQ-06 Ventas manuales y resultado real separado del proyectado.
- [ ] EQ-07 Origen �nico de gasto; sin duplicar receta, personal o provisi�n.
- [ ] EQ-08 Datos incompletos visibles; sin falso verde.

## Personal y n�mina - P0/P1, ampliaci�n confirmada

- [ ] NOM-01 Plantillas de puestos, plazas y empleados editables.
- [ ] NOM-02 Sueldo bruto, frecuencia, fecha, prestaciones y ubicaci�n.
- [ ] NOM-03 Adaptador del backend corregido 0.2.1 con versi�n y hash.
- [ ] NOM-04 ISR, subsidio, cuotas obreras y neto con estados originales.
- [ ] NOM-05 Cargas patronales e impuesto estatal desarrollados/validados o capturados con fuente.
- [ ] NOM-06 Distinguir neto, bruto, costo patronal y flujo de retenciones.
- [ ] NOM-07 Vigencias y escenarios no soportados; sin reutilizar tablas fuera de fecha.
- [ ] NOM-08 Costo laboral alimenta gastos una sola vez.
- [ ] NOM-09 Datos m�nimos y protecci�n de sueldos/exportaciones/respaldos.
- [ ] UX-05 Flujo guiado, detalle progresivo y prueba con usuario sin formaci�n contable.

## Configuraci�n y decisiones previas

- [x] CFG-01 Android confirmado; Flutter seleccionado para el proyecto nuevo.
- [ ] CFG-02 Definir nombre, identidad visual y configuraci�n del negocio.
- [ ] CFG-03 Ubicaci�n, moneda MXN, periodo y d�as de operaci�n.
- [ ] CFG-04 Confirmar pol�tica de impuestos y base de costos.
- [ ] CFG-05 Definir cobertura inicial de tiendas, categor�as y cat�logo.
- [ ] CFG-06 Definir acceso local y protecci�n de datos de personal.

## Pruebas y cierre completos

- [ ] QA-02 Ejecutar los 32 escenarios de aceptaci�n contra la implementaci�n.
- [ ] QA-03 Verificar precisi�n, redondeos, unidades y ausencia de doble conteo.
- [ ] QA-04 Probar migraciones, importaci�n, persistencia y restauraci�n.
- [ ] QA-05 Probar integraci�n laboral sin alterar resultados y estados del backend.
- [ ] QA-06 Validar tablas fiscales, ejercicio y jurisdicci�n antes de habilitar c�lculos.
- [ ] QA-07 Verificar recorrido completo con una persona sin formaci�n contable.
- [ ] QA-08 Probar dispositivo/plataforma elegida y funcionamiento sin conexi�n.
- [ ] REL-02 Entregar instalable o aplicaci�n ejecutable seg�n plataforma confirmada.
- [ ] REL-03 Manual de uso, respaldo, limitaciones y errores conocidos.
- [ ] REL-04 Mantener versi�n 0.0.1, checklist y log coherentes con evidencia real.

## L�mites de esta versi�n

Sin punto de venta, cobro, timbrado, declaraciones, inventario perpetuo o sincronizaci�n multiusuario. Actualizaci�n autom�tica de tiendas, OCR y nuevas integraciones se mantienen para etapas posteriores. La captura manual de ventas s� forma parte del seguimiento de equilibrio. Las casillas de documentaci�n no significan funcionalidades implementadas.

## Dependencias e idiomas - requisitos a�adidos

- [x] SDK-01 Revisar configuraci�n de Interpretando Ando en lectura, sin modificar su carpeta.
- [x] SDK-02 Identificar SDK Android 36, Build Tools 36.0.0, NDK 28.2 y Java 17 instalados.
- [x] DEP-01 Resolver y fijar dependencias de AdMob y cliente HTTP en pubspec.lock.
- [ ] ADS-01 Completar formatos, consentimiento y prueba de anuncios; actualmente solo inicializaci�n y App ID de prueba.
- [ ] LNG-01 Traducir la interfaz propia y ofrecer selector de idioma; localizaci�n Material instalada.
- [ ] LNG-02 Activar traducci�n de recetas mediante servicio seguro Google Cloud; cliente escrito, endpoint pendiente.
- [ ] QA-09 Resolver restricciones de loopback y completar pruebas visuales Android.

No marcar funcionalidades parciales como terminadas. Los 25 checks directos aprobados no equivalen al cierre de los 32 escenarios completos.

## Evidencia de compilaci�n del incremento inicial

- [x] BUILD-01 Generar APK Android debug 0.0.1+1 con AdMob incluido.
- [x] BUILD-02 Verificar paquete, versi�n y SDK del APK.
- [x] BUILD-03 An�lisis est�tico sin incidencias y 25 comprobaciones directas.
- [x] BUILD-04 Recorrido aut�nomo Inicio  Productos  formulario sin errores Flutter.
- [ ] BUILD-05 Instalar y probar en Android real/emulador con almacenamiento y archivos.

BUILD-01 no cierra REL-02 ni las pruebas integrales: se trata de un primer incremento parcial instalable, no del MVP completo.

- [x] BRAND-01 Nombre KitchGrid confirmado y aplicado a interfaz y etiqueta Android.

## Pr�xima versi�n - monetizaci�n solicitada

Planeado, todav�a sin implementar. Detalle y criterios en [PROXIMA_VERSION.md](PROXIMA_VERSION.md).

- [ ] MON-01 Activar configuraci�n comercial de AdMob.
- [ ] MON-02 Banner superior en Inicio.
- [ ] MON-03 Intersticiales de video en transiciones, con ubicaciones y frecuencia definidas.
- [ ] MON-04 Compra integrada no consumible para quitar anuncios con Google Play Billing.
- [ ] MON-05 Desactivar toda publicidad para compradores y recuperar la compra.
- [ ] MON-06 Consentimiento, app-ads.txt y declaraciones de privacidad actualizados.
- [ ] MON-07 Pruebas de anuncios, compras, restauraci�n y fallos sin p�rdida de datos.

