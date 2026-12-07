# Pruebas de aceptación

Estado: especificadas, no ejecutadas contra una app. Datos sintéticos. Cada ejecución deberá registrar versión, fecha, resultado y evidencia en LOG.md.

| ID | Escenario | Resultado esperado | Checklist |
| --- | --- | --- | --- |
| AC-01 | 4 × 250 g, $120, aprovechamiento 80%, consumo 100 g | $15 de ingrediente | CAT-03, CAT-04, COS-01 |
| AC-02 | Ingredientes $200, contingencia 5%, adicionales $20, 10 porciones | $230 lote; $23 porción | COS-02 |
| AC-03 | Costo $30, objetivo 30%, tasa ilustrativa 16% | $100 sin impuesto; $116 final | COS-04, COS-05 |
| AC-04 | Botella 750 ml por $300, servicio 50 ml, mezclador $6 | 15 servicios teóricos; $26 por servicio | COS-06 |
| AC-05 | Una línea sin precio en receta de 5 ingredientes | Costeo incompleto; no emitir total final como válido | PRE-04, COS-07 |
| AC-06 | Ingrediente en g y consumo en ml sin densidad | Solicitar equivalencia; no convertir automáticamente | CAT-03 |
| AC-07 | A contiene B; B contiene A | Rechazar ciclo indicando la ruta | REC-03 |
| AC-08 | Porciones cero o rendimiento de compra cero | Rechazar dato sin dividir entre cero | REC-04, COS-07 |
| AC-09 | Subreceta $100 por 1000 g; receta usa 150 g | $15 antes de costos propios de receta | REC-03, COS-01 |
| AC-10 | Precio sube de $100 a $120 | Recalcular al activarlo; cotización previa intacta | COS-08, HIS-01 |
| AC-11 | 1200 g netos, rendimiento 80%, paquete 1000 g por $100 | 1500 g brutos; 2 paquetes; desembolso $200; consumo $150; sobrante bruto 500 g | COM-01 |
| AC-12 | 5 líneas con costos $1, $2, $3, $4 y $5 | Total $15; ninguna línea omitida | REC-02, COS-01 |
| AC-13 | Contingencia de 0.5% sobre $100 | $0.50 de contingencia; total $100.50 | COS-02 |
| AC-14 | CSV con unidad desconocida y fila duplicada | Vista previa y resolución; sin duplicación silenciosa | IMP-01 |
| AC-15 | Respaldar y restaurar catálogo, receta y cotización | Mismos IDs, relaciones, fechas y resultados | DAT-02 |
| AC-16 | Cerrar y abrir app sin internet | Datos conservados y costeo disponible | DAT-01 |
| AC-17 | Precio antiguo o estimado | Fuente, fecha y advertencia visibles; uso explícito | PRE-03 |
| AC-18 | Precio gratuito declarado vs precio ausente | Cero válido con motivo; faltante incompleto | PRE-04 |
| AC-19 | Costo $30 con recargo 30% | $39 antes de impuesto; etiqueta de recargo | COS-04 |
| AC-20 | PDF/CSV de cotización guardada tras cambiar catálogo | Conserva valores y unidades históricos | EXP-01, HIS-01 |

Antes de entrega agregar pruebas de transacción interrumpida, migración, precisión decimal, archivo de entidades usadas y accesibilidad en la plataforma elegida. Correr pruebas del motor, integración de persistencia y recorrido real de crear producto → receta → cotización → respaldo/restauración.

## Casos añadidos — 0.0.1

| ID | Escenario sintético | Resultado esperado |
| --- | --- | --- |
| AC-21 | Precio 100, variable 40, fijo asignado 3000 | Equilibrio 50 unidades; primera utilidad en 51 |
| AC-22 | Mismo producto, utilidad objetivo 1200 | 70 unidades; resultado 1200 |
| AC-23 | Variable igual o mayor a precio | Sin equilibrio alcanzable por aumento de volumen de ese producto |
| AC-24 | A: P100/V40, B: P50/V30, mezcla unidades 50/50, F4000 | 50 A + 50 B; ventas netas 7500; resultado 0 |
| AC-25 | Mismo escenario, utilidad objetivo 2000 | 75 A + 75 B; ventas netas 11250; resultado 2000 |
| AC-26 | Sueldo fijo ya incluido en gasto y prorrateado para precio | Contar una sola vez en equilibrio |
| AC-27 | Bruto 10000, retenciones 1000, cargas 2000, provisión 500 | Neto aritmético 9000; costo laboral 12500; no validar tasas con este ejemplo |
| AC-28 | Deducción desconocida al llamar backend corregido | Neto bloqueado; dato pendiente visible |
| AC-29 | Fecha de nómina 2027 con catálogo solo 2026 | Fecha no soportada; sin copiar tarifas anteriores |
| AC-30 | Falta carga patronal o gasto material | Equilibrio parcial/estimado; sin verde definitivo |
| AC-31 | Gastos mixtos y asignación de compartidos | Componentes reconcilian con origen; porcentajes no exceden total |
| AC-32 | Meta calculada supera capacidad; redondeo cambia mezcla | Advertir capacidad y recalcular resultado entero |

Adicionalmente validar copia de plantilla sin datos personales, periodicidades con calendario, protección de exportaciones y conservación de estados fiscales. Prueba de usabilidad conforme a UX_INTUITIVA.md pendiente.
