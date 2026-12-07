# Catálogo y precios en México

## Estrategia

Base propia que funciona sin integraciones externas. Precargar una selección curada de ingredientes y presentaciones de Costco, Sam's y supermercados mexicanos. Cantidad inicial propuesta: 150–300 ingredientes; pendiente de acordar y poblar. No hay precios recopilados ni conectores implementados en esta entrega.

## Captura mínima

Nombre, marca, presentación exacta, contenido total, unidad, tienda/proveedor, precio, fecha, fuente y ubicación/canal cuando afecten la oferta. Código de barras opcional: identifica presentación, no garantiza precio ni equivalencia culinaria.

## Tipos de fuente

| Fuente | Uso | Control |
| --- | --- | --- |
| Compra confirmada | Costeo real | Fecha e importe efectivamente pagado |
| Captura manual de proveedor | Cotización | Vigencia y presentación verificadas |
| Catálogo de tienda | Referencia | URL, ubicación, canal y fecha |
| Datos abiertos Profeco | Referencia complementaria | Revisar cobertura, formato y correspondencia |
| Estimación del usuario | Simulación | Etiqueta de estimado y motivo |

Preferir compras confirmadas al sugerir, pero exigir selección explícita cuando haya alternativas. La política elegida debe quedar registrada en cada cotización.

## Actualización

Primera etapa: manual y CSV con vista previa. Posteriormente evaluar conectores por cadena con acceso permitido, normalización, pruebas y manejo de cambios. No prometer API pública, actualización en tiempo real ni cobertura nacional completa. OCR y facturas quedan para otra etapa, siempre con revisión antes de confirmar.

## Calidad

- Diferenciar precio de paquete, pieza, kg y peso variable.
- Separar condiciones de membresía, promociones y costos de envío.
- No comparar marcas o especificaciones incompatibles como sustituciones automáticas.
- Mostrar antigüedad; umbral de aviso configurable, propuesta inicial de 30 días.
- Impedir que un fallo externo elimine el último precio conservado o lo marque como nuevo.
- Mantener referencias separadas de costos reales; sin precio disponible, pedir captura.
- No copiar recetas ni datos internos de los archivos analizados al catálogo inicial.
