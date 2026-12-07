# Registro de decisiones

Confirmado significa solicitado explícitamente por el usuario. Propuesto identifica diseño aún revisable; no representa una autorización de publicación o contratación.

| ID | Estado | Decisión y motivo |
| --- | --- | --- |
| D-01 | Confirmado | App de recetas y costeos con base de productos; aprovechar lógica de fórmulas y automatizaciones, no los datos de negocio |
| D-02 | Confirmado | Considerar supermercados y clubes de México, incluidos Costco y Sam's |
| D-03 | Confirmado | Crear alcance, checklist, README, árbol de decisión, log y documentación general |
| D-04 | Propuesto | Base propia y operación local independiente de fuentes externas |
| D-05 | Propuesto | Ingrediente separado de presentación comercial y precio histórico |
| D-06 | Propuesto | Costeo incompleto nunca se muestra como cero ni se emite como final |
| D-07 | Propuesto | Historial de cotizaciones inmutable y actualización explícita de precios |
| D-08 | Propuesto | Flutter y SQLite; confirmar plataformas antes de implementación |
| D-09 | Propuesto | MVP sin cuenta, servidor, anuncios ni pagos |
| D-10 | Propuesto | 150–300 ingredientes de semilla; no recopilados todavía |

## Pendientes que condicionan implementación

| ID | Pregunta | Propuesta inicial | Cuándo resolver |
| --- | --- | --- | --- |
| P-01 | ¿Android, Windows, web o combinación? | Android y evaluar escritorio | Antes del esqueleto de app |
| P-02 | ¿Uso personal o varios negocios/usuarios? | Un espacio local | Antes de esquema y permisos |
| P-03 | ¿Costo de compra con impuestos incluidos o separables? | Conservar precio pagado como dato; definir base de costeo explícita | Antes de costeo fiscal y semilla |
| P-04 | ¿Qué ciudad/CP y cadenas cubrir primero? | Una ubicación y catálogo acotado | Antes de recopilar precios |
| P-05 | Nombre de la app | KitchGrid confirmado por el usuario | Resuelto el 2026-12-07; identidad visual pendiente |
| P-06 | ¿Catálogo inicial y categorías prioritarias? | Abarrotes, frescos, lácteos y bebidas | Antes de poblar semilla |

Para cambiar una decisión registrar fecha, motivo, impacto y documentos afectados. No marcar una propuesta como confirmada sin evidencia del usuario.

## Ampliación solicitada el 2026-12-07

| ID | Estado | Decisión |
| --- | --- | --- |
| D-11 | Confirmado | Equilibrio por producto y total; gastos para saber cuánto vender y estar en utilidad |
| D-12 | Confirmado | Plantillas de personal y nómina; revisar y aprovechar backend laboral México para impuestos |
| D-13 | Confirmado | Toda la experiencia debe ser muy intuitiva |
| D-14 | Propuesto | Reutilizar la copia corregida 0.2.1 mediante adaptador; no el original 0.2.0 |

Pendientes adicionales: entidad federativa para impuesto sobre nómina; modo presupuesto/cálculo; política de asignación de gastos compartidos; mezcla de ventas y capacidad; protección de datos de personal. Las decisiones fiscales requieren fuentes vigentes antes de implementar; no impiden documentar el módulo.

## Inicio de implementación

- Confirmado por el usuario: Android, versión 0.0.1 y avance siguiendo el checklist, explicando bloqueos sin saltarlos.
- La ubicación la configura cada cliente; P-04 deja de ser una pregunta al dueño del proyecto. La aplicación debe solicitarla cuando corresponda.
- Flutter seleccionado como implementación; sin cambios en los proyectos previos.
- Confirmado: añadir AdMob y ambas funciones de idiomas, interfaz y traducción de recetas.
- La carpeta de Interpretando Ando solo puede consultarse: no mover ni modificar nada.
- La integración de Google Cloud necesita servicio y configuración; no se autorizan por este requisito despliegues facturables ni publicación comercial automática.

## Nombre confirmado

2026-12-07: el usuario confirma KitchGrid como nombre de la app. Sustituye el nombre provisional. La versión permanece 0.0.1.
