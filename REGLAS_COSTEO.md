# Reglas del motor de costeo

Todos los ejemplos son sintéticos. Calcular con decimal, conservar precisión interna y redondear moneda al presentar. Definir una regla única de redondeo en implementación y probarla. No sumar importes previamente redondeados para obtener el costo interno.

## Unidades y compra

- Masa: g; volumen: ml; conteo: pieza. 1 kg = 1000 g; 1 L = 1000 ml.
- No convertir masa a volumen sin densidad del ingrediente; ni piezas a gramos sin peso por pieza.
- Cantidad total del paquete = unidades interiores × contenido por unidad.
- Cantidad aprovechable = cantidad comprada × rendimiento aprovechable.
- Costo base = costo de adquisición asignado / cantidad aprovechable.
- Rendimiento debe ser mayor que 0 y menor o igual a 1. Para transformaciones que aumentan peso/volumen usar rendimiento de subreceta, no merma de compra.
- Si se utiliza contenido drenado, este sustituye el contenido relevante antes de aplicar una pérdida adicional distinta y documentada. No aplicar dos veces la misma merma.
- Registrar flete y descuentos asignados por separado; no mezclar precios por paquete con precios por kg.

Ejemplo: paquete de 4 × 250 g por $120, rendimiento 80%: 800 g aprovechables; $0.15/g. Usar 100 g cuesta $15.

## Recetas y subrecetas

1. Costo de línea = cantidad neta requerida en unidad base × costo base.
2. Costo de ingredientes del lote = suma de todas las líneas válidas.
3. Contingencia del lote = costo de ingredientes × tasa de contingencia.
4. Costo total del lote = ingredientes + contingencia + costos adicionales del lote.
5. Costo por porción = costo total del lote / porciones obtenidas.
6. Costo por unidad de subreceta = costo total de su lote / rendimiento final medido.

Registrar rendimiento final y número de porciones como campos distintos. La cantidad de subreceta utilizada debe expresarse en su unidad de salida. El motor detecta dependencias cíclicas. No volver a cargar costos adicionales heredados de la subreceta. Si se aplica contingencia en varios niveles, mostrarlo y permitir desactivarla para evitar acumulación inadvertida.

Ejemplo: ingredientes $200, contingencia 5%, empaque $20 por lote y 10 porciones: ($200 + $10 + $20) / 10 = $23 por porción.

## Precios de venta

- Precio sin impuesto por porcentaje objetivo de costo = base de costo por porción / porcentaje objetivo.
- Precio sin impuesto por recargo = base de costo × (1 + recargo).
- Margen sobre la base seleccionada = (precio sin impuesto − base de costo) / precio sin impuesto.
- Precio final = precio sin impuesto × (1 + tasa de impuesto de venta configurada).
- Precio sin impuesto desde precio final = precio final / (1 + tasa).
- Porcentaje real de costo = base de costo / precio sin impuesto.

La base de costo debe mostrarse: ingredientes o costo completo. Porcentaje objetivo mayor que 0 y menor o igual a 1; porciones y precios de venta mayores que 0. Un resultado no representa utilidad neta si hay gastos excluidos. Los impuestos de compra requieren la política definida en DECISIONES.md; el multiplicador de venta no resuelve su tratamiento.

Ejemplo: costo $30, objetivo 30%: precio $100 antes de impuesto; con tasa ilustrativa 16%, $116. Un recargo de 30% daría $39, no $100.

## Copeo

Costo de líquido servido = costo de botella / volumen aprovechable de botella × ml del servicio. Agregar mezcladores como líneas de receta. Mostrar servicios teóricos fraccionarios para costeo y servicios completos para planeación.

Ejemplo: botella 750 ml por $300, sin merma, servicio 50 ml: 15 servicios, $20 de líquido. Mezclador $6: costo $26. No dividir un costo por litro entre copas por botella.

## Compras y escalado

Factor de escalado = producción solicitada / producción base en la misma unidad. Para compras, convertir cantidad neta a cantidad bruta según rendimiento y consolidar por presentación elegida. Paquetes = techo(cantidad bruta requerida / contenido por paquete). Separar costo consumido, desembolso y sobrante. No descontar existencias en MVP.

## Faltantes y estados

Sin precio, unidad incompatible o rendimiento inválido: costeo incompleto, con diagnóstico por línea y sin emisión final. Un cero solo es válido si se declara gratuito con motivo. Una línea completamente vacía no participa. No reemplazar errores por cero ni reutilizar silenciosamente precios antiguos.

## Ampliación de equilibrio y nómina

Ver EQUILIBRIO_Y_GASTOS.md para contribución, mezcla y metas. El costo completo para fijar precios y el variable usado en contribución son bases distintas. Los fijos prorrateados no se descuentan dos veces. Ver PERSONAL_NOMINA_MX.md: bruto más cargas patronales y provisiones incrementales; retenciones del trabajador no se añaden otra vez al bruto. Incluir faltantes de costo patronal en el estado de completitud.
