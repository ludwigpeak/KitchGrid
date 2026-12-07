# Modelo de datos conceptual

| Entidad | Campos principales |
| --- | --- |
| Ingrediente | id, nombre, categoría, dimensión, unidad base, activo |
| Equivalencia | id, ingrediente_id, unidad origen/destino, factor, fuente |
| Proveedor | id, nombre, tipo, ubicación opcional |
| Presentación | id, ingrediente_id, proveedor_id, marca, código opcional, cantidad interior, unidades por paquete, unidad, contenido drenado opcional |
| Rendimiento | id, ingrediente/presentación, fracción aprovechable, motivo, fecha |
| Precio | id, presentación_id, importe, moneda, base de precio, fuente, fecha observada, fecha capturada, ubicación, canal, promoción, tratamiento de impuesto |
| Selección de costeo | ingrediente/presentación, precio_id preferido, política y alcance de selección |
| Receta | id, tipo, nombre, versión, rendimiento final, unidad de salida, porciones, preparación, equipo, estado |
| Línea de receta | id, receta_id, orden, ingrediente_id o subreceta_id, cantidad, unidad, presentación preferida opcional |
| Costo adicional | id, receta_id, categoría, importe, base por lote o porción |
| Configuración de costeo | receta_id, contingencia, base de costo, objetivo, modo de precio, tasa de venta, precio final opcional |
| Cotización | id, fecha, revisión, copia de líneas, precios, equivalencias, rendimientos, reglas y totales |
| Evento de auditoría | id, fecha, acción, entidad, id entidad, cambios relevantes, origen |
| Importación | id, fecha, archivo, filas aceptadas/rechazadas, resultado |

## Integridad

- IDs independientes del nombre y posición en pantalla.
- Una línea apunta a ingrediente o subreceta, nunca a ambos.
- Prohibir ciclos directos e indirectos entre recetas.
- Archivar entidades utilizadas; conservar dependencias históricas.
- Un precio nuevo agrega historial; corregir un error deja evidencia.
- Validar cantidades, moneda, dimensiones y unicidad contextual de códigos.
- Índices para búsqueda por nombre, código, presentación y fecha.
- Cotización independiente de cambios posteriores en el catálogo.
- Importación en transacción: errores visibles, sin altas parciales silenciosas.
- Respaldo con versión de esquema, fecha y validación de integridad.

No se incorpora información empresarial de los Excel como semilla. Catálogo inicial y ejemplos requieren procedencia o etiqueta sintética.

## Entidades añadidas en 0.0.1

Gasto con componentes y frecuencia; asignación por producto; escenario y mezcla de ventas; días abiertos y capacidad; ventas manuales; puesto y plaza; empleado; relación salarial versionada; periodo/concepto de nómina; acumulados fiscales; provisiones; cálculo con versión de parámetros; enlace único nómina-gasto.

Gastos compartidos y mixtos deben reconciliar con el importe de origen. Cada empleado/periodo/concepto tiene control de duplicación. Los datos salariales se excluyen de exportaciones generales. Los escenarios guardan precios, costos, mezcla, cargas laborales y reglas utilizadas.
