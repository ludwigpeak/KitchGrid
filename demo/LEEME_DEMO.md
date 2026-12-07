# KitchGrid — demo ficticia basada en Provenza

Datos de prueba autorizados por el usuario. Solo se toma como referencia la estructura de Provenza 2.1 y los nombres chilaquiles/arroz salvaje. Ingredientes, cantidades, precios, gastos, personal y ventas se inventaron para demostrar el funcionamiento; no son registros de Provenza ni precios reales de supermercados.

## Contenido

- 12 productos con unidad de compra, precio, fuente estimada y rendimiento.
- 4 recetas: arroz salvaje (subreceta), chilaquiles con pollo, pollo con arroz salvaje y limonada.
- 8 gastos fijos mensuales y 2 puestos de personal con presupuesto ficticio.
- 3 registros de ventas ficticias, agrupados por producto.
- Imprevistos 5%, objetivo de costo 30% e impuesto de venta de ejemplo 16%.

La nómina no calcula impuestos. Las cargas son supuestos etiquetados; el presupuesto queda parcial para evitar presentarlo como costo patronal confirmado. El negocio y los registros tienen etiqueta DEMO.

## Resultados de referencia si la app no tenía otros datos

| Concepto | Resultado |
| --- | --- |
| Costo por porción de arroz salvaje | $4.16 |
| Costo por porción de chilaquiles con pollo | $27.14 |
| Costo por porción de pollo con arroz | $27.51 |
| Costo por porción de limonada | $8.43 |
| Ventas ficticias netas | $102,500.00 |
| Costo variable vendido | $26,693.83 |
| Gastos fijos y personal presupuestado | $65,825.00 |
| Resultado parcial ficticio | $9,981.17 |

En la meta de ventas usa la mezcla por unidades: chilaquiles 25%, pollo con arroz 18.75%, limonada 56.25%. La subreceta no participa como producto vendido. Con los supuestos de la demo, el plan entero que cubre costos tiene ventas netas de $89,175.00; para alcanzar al menos $15,000 de resultado, el plan requiere $109,675.00 de ventas netas y produce $15,287.60 de resultado. Los planes mantienen la mezcla en lotes enteros.

## Carga por ADB

El cargador es `tool/configure_device_demo.py`. Requiere Python, Dart y ADB. Comprueba la app debug, exige una sola tableta autorizada (o `--serial`), detiene KitchGrid, respalda su SQLite, valida los datos con el motor Dart y agrega los registros por ID sin borrar los anteriores. Verifica la copia y vuelve a abrir la app. La carga repetida conserva los mismos productos y recetas sin duplicarlos. Los registros anteriores pueden cambiar los totales frente a la tabla de referencia.

Desde el proyecto actual, ejecutar en una terminal normal:

```powershell
python "C:\Users\alber\OneDrive\Documentos\ChatGPT\micro apps\recetas_costeos\app\tool\configure_device_demo.py"
```

El respaldo se crea junto al JSON en `backups`, con fecha. Contiene datos de la app; conservarlo de forma privada. El paquete distribuido no incluye datos existentes de la tableta ni claves ADB.

## Verificación y límite actual

La demo pasó la validación del motor real de KitchGrid. Se comprobó localmente que la mezcla preserva registros anteriores y no duplica los de demo, y se verificó integridad SQLite en una base de prueba. El cargador pasó compilación sintáctica Python.

La carga desde el ejecutor del agente NO se completó: ADB no pudo iniciar/comunicarse con su servidor local en tcp:5037. No se accedió ni modificó la base de la tableta desde ese intento. La ejecución real del cargador y la revisión visual en la tableta siguen pendientes; no se afirma una instalación de datos ya realizada.
