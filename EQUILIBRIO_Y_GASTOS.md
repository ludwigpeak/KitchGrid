# Punto de equilibrio y gastos del negocio

Requisito solicitado el 2026-12-07. MVP ampliado desde documentación 0.0.1. Sin implementación todavía.

## Qué responde la app

- ¿Cuánto aporta cada producto después de pagar los costos que genera cada venta?
- ¿Cuántas unidades debo vender para cubrir sus costos fijos asignados?
- ¿Cuánto debe vender el negocio, con su mezcla de productos, para cubrir todos sus gastos?
- ¿Cuánto más necesito vender para alcanzar una utilidad objetivo?
- ¿La meta es posible con mis días de operación y capacidad?

## Registro de gastos

Plantillas editables: renta; luz; agua; gas; internet; personal; limpieza; mantenimiento; administración; comisiones y plataformas; publicidad; seguros; otros. Los ingredientes de recetas llegan automáticamente desde el costeo.

| Clasificación | Comportamiento | Ejemplos a confirmar por negocio |
| --- | --- | --- |
| Fijo | No cambia dentro del rango de operación seleccionado | Renta y sueldos fijos |
| Variable | Crece con ventas o producción | Ingredientes, empaques, comisiones |
| Mixto | Parte fija más parte según actividad | Servicios y personal por demanda |
| Escalonado | Cambia al superar un límite de capacidad | Contratar otro turno |

No clasificar por nombre automáticamente: luz, agua y gas pueden tener componentes fijos y variables. El formulario sugiere y el usuario confirma. Cada gasto guarda importe, frecuencia, periodo, clasificación, base de asignación, fuente y estado real/presupuestado/estimado. Gastos mixtos se dividen en dos componentes vinculados al mismo origen.

Vista base mensual, con periodo y calendario visibles. Gastos bimestrales/anuales pueden provisionarse por meses; los flujos de efectivo conservan fecha de pago. No confundir un mes de calendario con cuatro semanas: normalizar mediante calendario o convención explícita. Inversiones, pagos de principal e impuestos sobre utilidad no son gastos variables de receta: registrarlos aparte y no incluirlos silenciosamente en equilibrio operativo.

## Fórmulas por producto

P = precio neto de venta por unidad; V = costo variable unitario; M = P − V; F = costo fijo asignado al producto para el periodo; U = utilidad operativa objetivo.

- Contribución unitaria: M = P − V.
- Equilibrio teórico: Q = F / M, solo si M > 0.
- Unidades enteras para cubrir costos: techo(F / M).
- Primera cantidad con ganancia estrictamente positiva: piso(F / M) + 1.
- Unidades para alcanzar al menos U: techo((F + U) / M), con U > 0.
- Resultado del producto a q unidades: q × M − F.

Si M <= 0, vender más no cubre los costos fijos con ese producto: mostrarlo y ofrecer cambiar precio/costo. Si F = 0, el equilibrio es cero unidades y la primera venta aporta ganancia operativa cuando M > 0. Sin asignación de fijos solo se puede afirmar contribución, no rentabilidad completa del producto.

Ejemplo sintético: P=$100, V=$40, F=$3000. Cada unidad aporta $60. 50 unidades cubren costos; 51 generan $60 de resultado. Para al menos $1200 de utilidad: 70 unidades.

## Gastos compartidos

Ofrecer asignación manual o por porcentaje explícito. Los porcentajes deben sumar 100% del monto que se decide repartir, con remanente visible si está pendiente. No imponer partes iguales. Guardar la base y permitir comparar escenarios. El equilibrio individual depende de esa asignación; no sumar equilibrios individuales como si fueran una meta total independiente de la mezcla.

Evitar doble conteo mediante ID de origen: un sueldo fijo registrado como gasto del negocio no vuelve a contarse como costo variable de receta. Se puede mostrar costo completo con prorrateo para fijar precios, pero el cálculo de contribución excluye ese prorrateo y descuenta el fijo una sola vez. Lo mismo aplica a ingredientes, energía y provisiones de prestaciones.

## Equilibrio de varios productos

Modo mezcla por unidades: pesos w_i >= 0, suma 1; contribución ponderada M_p = suma(w_i × M_i). Si M_p > 0, unidades teóricas totales = F_total / M_p. La mezcla propuesta se muestra junto al resultado. Para obtener un plan entero, redondear cantidades y recalcular ingresos, costos y resultado; no declarar equilibrio si el plan final sigue en pérdida.

Modo mezcla por ingresos: participaciones s_i suman 1; razón de contribución ponderada R = suma(s_i × (P_i − V_i) / P_i). Ventas netas de equilibrio = F_total / R, solo si R > 0. Ventas para utilidad U = (F_total + U) / R. No aplicar pesos de unidades a porcentajes de ingresos.

Si no hay mezcla, permitir escenario de un solo producto que cubra todo el negocio o solicitar ventas previstas por producto; no inventar una mezcla. La proyección asume precios, costos y capacidad dentro del rango indicado; si se activa un gasto escalonado, recalcular.

Ejemplo: A precio $100, variable $40; B precio $50, variable $30; mezcla por unidades 50/50; fijos $4000. Contribución promedio $40: equilibrio con 100 unidades (50 A y 50 B), $7500 de ventas netas. Para $2000 de utilidad: 150 unidades (75 y 75), $11250 de ventas netas.

## Tablero intuitivo

- Mostrar “Te faltan $X de contribución para cubrir gastos”, unidades por producto, ventas en pesos y meta por día abierto.
- Tres estados: pérdida (rojo), equilibrio (ámbar), utilidad positiva (verde). Acompañar color con texto y cifra; nunca llamar verde al resultado cero.
- Separar proyección de ventas registradas. El MVP permite captura manual diaria o resumen por producto; no requiere punto de venta.
- Indicar cobertura de gastos y datos faltantes. Si falta un costo material, mostrar escenario incompleto en vez de verde definitivo.
- Comparar base, aumento de precios, reducción de costos y contratación, sin sobrescribir el escenario guardado.
- Resultado es operativo antes de impuesto sobre utilidades y conceptos excluidos, identificado en pantalla. No equivale a saldo disponible en banco.

## Datos adicionales

Gasto y sus componentes; regla de asignación; periodo operativo y días abiertos; escenario de ventas; línea por producto con unidades o participación; capacidad; utilidad objetivo; ventas capturadas; resultado histórico con versiones de costos y nómina utilizadas.
