# Arquitectura propuesta

Estado: propuesta; stack y plataforma pendientes. Considerando las otras micro apps del proyecto, Flutter con SQLite local es una opción para Android y escritorio. Confirmar destinos antes de elegir bibliotecas y exportadores. iOS requerirá compilación y pruebas específicas en su entorno.

## Capas

| Capa | Responsabilidad |
| --- | --- |
| Interfaz | Formularios, navegación, accesibilidad y presentación |
| Aplicación | Casos de uso: costear, escalar, cotizar, importar y respaldar |
| Dominio | Unidades, rendimiento, recetas, dependencias y cálculo decimal |
| Persistencia | Repositorios, transacciones, migraciones e historial |
| Intercambio | CSV, PDF y respaldo versionado |
| Fuentes externas futuras | Adaptadores independientes del cálculo |

El motor será determinista y verificable sin interfaz ni red. Recibe cantidades y una selección de precios explícita; devuelve desglose, advertencias y estado de completitud. La interfaz no contiene fórmulas duplicadas.

## Persistencia y auditoría

Escrituras transaccionales, migraciones con respaldo previo y restauración validada antes de reemplazar datos. La bitácora de la app registra cambios relevantes de catálogo, precio, receta e importaciones; no necesita guardar credenciales ni información personal de tickets. Diferenciar esta auditoría de LOG.md, que es la bitácora del proyecto.

## Estructura futura sugerida

| Ruta | Contenido |
| --- | --- |
| src/domain | Entidades y motor |
| src/application | Casos de uso |
| src/data | Repositorios y migraciones |
| src/ui | Pantallas |
| src/integrations | Importación y exportación |
| tests | Pruebas de dominio y aceptación |
| docs | Documentación mantenida |

Estas rutas son conceptuales y se adaptarán al stack. No existe implementación en esta versión.

## Módulos añadidos

Motor de equilibrio independiente; gastos con identidad de origen; personal y periodos de nómina; adaptador del motor laboral v0.2.1 sin cambiarlo en esta fase. Separar cálculo fiscal, costo patronal y proyección operativa. Conservar CALCULATED, ESTIMATED, INSUFFICIENT_DATA, UNSUPPORTED_SCENARIO y UNSUPPORTED_EFFECTIVE_DATE; la interfaz los explica sin ocultarlos.

El catálogo laboral observado cubre 2026 y no habilita otros ejercicios. Cargas patronales e impuesto estatal son brechas explícitas; tampoco se implementaron al escribir estos documentos.

## Implementación inicial

Android confirmado. Se eligió Flutter con SQLite nativo mediante MethodChannel, sin dependencia externa de SQLite. El almacenamiento inicial usa un documento de estado versionado dentro de una transacción SQLite; el esquema relacional completo permanece pendiente. No hay servidor de negocio. AdMob y cliente de traducción son módulos independientes; traducción remota requerirá servicio seguro.
