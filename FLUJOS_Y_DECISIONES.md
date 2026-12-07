# Flujos y árbol de decisiones

## Navegación propuesta

| Pantalla | Acciones |
| --- | --- |
| Inicio | Abrir recetas y resolver costos pendientes |
| Productos | Buscar ingrediente, agregar presentación, rendimiento y precio |
| Recetas | Crear alimento, bebida o subreceta; editar cantidades y preparación |
| Costeo | Revisar desglose, fuente de precios y escenarios de venta |
| Producción y compras | Escalar, consolidar cantidades y calcular paquetes |
| Historial | Abrir cotización y crear una revisión |
| Ajustes | Unidades, tasas, respaldo, restauración e importación |

## Seleccionar ingrediente

```mermaid
flowchart TD
 A[Buscar ingrediente] --> B{¿Existe?}
 B -->|No| C[Crear ingrediente y unidad]
 B -->|Sí| D[Seleccionar presentación]
 C --> D
 D --> E{¿Precio disponible?}
 E -->|No| F[Capturar precio y fuente]
 E -->|Sí| G[Confirmar precio y fecha]
 F --> G
 G --> H{¿Unidad compatible?}
 H -->|Sí| I[Agregar a receta]
 H -->|No| J[Definir equivalencia específica]
 J --> H
```

## Emitir costeo

```mermaid
flowchart TD
 A[Calcular receta] --> B{¿Hay ciclos o datos inválidos?}
 B -->|Sí| C[Mostrar dependencias y campos]
 C --> A
 B -->|No| D{¿Faltan costos?}
 D -->|Sí| E[Resolver precio o costo gratuito]
 E --> A
 D -->|No| F[Calcular lote y porciones]
 F --> G[Elegir base y objetivo de precio]
 G --> H[Revisar impuesto y precio final]
 H --> I[Guardar cotización inmutable]
```

## Actualización de precios

Un precio nuevo muestra la diferencia y las recetas afectadas. El usuario decide si pasa a ser el precio activo. Las recetas actuales se recalculan con la selección confirmada; las cotizaciones históricas conservan sus valores. Ante referencia antigua, mostrar edad y permitir su uso explícito sin presentarla como precio actual.

## Comparación y compra

Comparar solo productos funcionalmente equivalentes y con unidad aprovechable comparable. El precio por gramo más bajo puede exigir un desembolso mayor: mostrar ambos. Promociones condicionadas solo participan cuando se cumple la cantidad o membresía declarada.

## Equilibrio y personal

Agregar Equipo y nómina, Gastos y Metas de venta según UX_INTUITIVA.md.

```mermaid
flowchart TD
 A[Ingresar gastos y personal] --> B{¿Costos completos?}
 B -->|No| C[Mostrar pendientes o presupuesto estimado]
 B -->|Sí| D[Seleccionar productos y mezcla]
 C --> D
 D --> E{¿Contribución positiva?}
 E -->|No| F[Revisar precio y costos]
 F --> D
 E -->|Sí| G[Calcular equilibrio y utilidad objetivo]
 G --> H{¿Alcanza la capacidad?}
 H -->|No| I[Revisar escenario y gastos escalonados]
 I --> D
 H -->|Sí| J[Mostrar meta y nivel de certeza]
```

Un escenario estimado conserva su etiqueta aunque el resultado sea positivo; no equivale a verde definitivo.
