# Alcance

## Objetivo

Permitir que una persona o pequeño negocio conozca el costo trazable de sus recetas, compare presentaciones de compra y simule precios de venta. Aprovechar la lógica útil de los archivos revisados, corrigiendo sus inconsistencias; no importar sus datos de negocio por defecto.

## MVP propuesto

- Catálogo editable de ingredientes por categoría, con unidades y rendimiento.
- Presentaciones por marca/proveedor: contenido, piezas por paquete y código de barras opcional.
- Historial de precios en MXN con fuente, fecha, tienda y ubicación/canal cuando corresponda.
- Selección explícita del producto y precio que abastece cada ingrediente; sin sustituciones silenciosas.
- Recetas de alimentos y bebidas, preparación, equipo, observaciones y fotografía opcional.
- Subrecetas reutilizables con rendimiento en masa, volumen o porciones; detección de ciclos.
- Costo por lote y por porción, merma, contingencia configurable y costos adicionales.
- Simulación por porcentaje objetivo de costo o recargo; visualización del margen sobre la base de costo elegida.
- Precio final editable y desglose de impuesto configurado, sin asumir un régimen fiscal.
- Botellas y copeo con tamaño de servicio, rendimiento y mezcladores.
- Escalado de producción y lista de compras consolidada, con paquetes enteros y sobrantes.
- Exportación de ficha y costeo a PDF; intercambio de catálogo por CSV y respaldo restaurable.
- Cotizaciones guardadas con copia de costos, cantidades y reglas usadas.
- Uso local sin cuenta como propuesta inicial; persistencia transaccional y funcionamiento sin internet.

## Fuera del MVP

- Punto de venta, cobro, facturación, contabilidad y balances; timbrado de nómina, declaraciones y pagos a autoridades. El presupuesto de personal y nómina ordinaria dentro de cobertura validada sí se incorpora al MVP ampliado.
- Inventario perpetuo, lotes, caducidades y órdenes de compra automáticas.
- Sincronización entre usuarios o dispositivos.
- Captura automática de todos los productos o precios de todas las cadenas.
- OCR de tickets, integración de facturas y actualización automatizada de tiendas.
- Cálculo nutricional, garantía de alérgenos o cumplimiento fiscal automatizado.
- Publicación en tiendas y cobros Premium. AdMob se incorpora por solicitud posterior: SDK de prueba en el incremento inicial; monetización comercial pendiente.

## Etapas y cierre

| Etapa | Entrega | Condición de cierre |
| --- | --- | --- |
| 0 | Especificación | Documentos revisados y decisiones bloqueantes resueltas |
| 1 | Motor y base | Casos de unidades, merma, subrecetas y precios aprobados |
| 2 | MVP local | Crear producto, receta y costeo; persistir y restaurar |
| 3 | Entrega usable | Exportaciones, compras, validación y prueba en dispositivo |
| 4 | Ampliaciones | Solo con alcance y criterios propios |

## Criterio general de terminado

La app calcula de manera reproducible, identifica costos faltantes, conserva cotizaciones históricas y recupera datos desde respaldo. Se entrega con versión, evidencia de pruebas, limitaciones conocidas y manual. La cobertura de catálogo se informa con cantidades reales, nunca con un objetivo presentado como completado.

## Ampliación confirmada — 0.0.1

Se incorporan punto de equilibrio por producto y total, gastos fijos/variables/mixtos, objetivos de utilidad, mezcla de ventas, metas por día abierto y registro manual de ventas para seguimiento. También plantillas de puestos y empleados, presupuesto de nómina, integración del backend laboral mexicano y costo laboral conectado a gastos sin duplicaciones.

El cierre del MVP exige los casos AC-21 a AC-32 además de los anteriores. Cargas patronales e impuesto estatal requieren desarrollo y validación o captura documentada con estado visible. El backend revisado no acredita cobertura patronal integral. Ver EQUILIBRIO_Y_GASTOS.md, PERSONAL_NOMINA_MX.md y UX_INTUITIVA.md.

## Idiomas y anuncios

Se incorporan interfaz multilingüe y traducción de recetas por solicitud expresa. Cada cliente configura su estado/ciudad/CP. La interfaz propia aún está en español; cliente remoto y dependencias preparados no equivalen a traducción activa. Ver estado del incremento.
