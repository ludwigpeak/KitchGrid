# Personal, nómina y costo laboral México

Requisito solicitado el 2026-12-07. Objetivo: plantillas de personal, presupuesto de nómina y conexión del costo laboral con el equilibrio del negocio. No implica timbrado, pagos, altas IMSS o declaraciones.

## Plantillas e interfaz

Plantilla vacía y ejemplos sintéticos para cocina, servicio, caja/barra, limpieza y administración. Campos: nombre o alias, puesto, área, fecha de ingreso, sueldo bruto, frecuencia de pago, ubicación, prestaciones pactadas y estado activo. Número de plazas y sueldo por puesto permiten presupuestar vacantes sin crear empleados ficticios. RFC, CURP y NSS no son obligatorios para planear costos.

Cada ficha muestra dos tarjetas: “Recibe el empleado” y “Le cuesta al negocio”. El formulario pregunta primero sueldo y periodicidad; después solicita solo los datos adicionales necesarios para el cálculo elegido. Aclarar bruto vs neto con ejemplo. No convertir automáticamente sueldo neto deseado a bruto: el motor revisado no soporta ese inverso.

La periodicidad contractual, días pagados, días cotizados y mes fiscal permanecen separados. Semana, quincena y mes usan las convenciones explícitas del contrato; no multiplicar cualquier nómina semanal por cuatro.

## Revisión del backend existente

Inspección estática realizada en esta sesión; no se ejecutaron nuevamente sus pruebas ni se modificó su código.

| Ubicación relativa al workspace | Versión observada | Conclusión |
| --- | --- | --- |
| backend/pubspec.yaml | 0.2.0 | Original anterior; no elegirlo como base frente a la copia corregida |
| mi_sueldo_mx/packages/laboral_backend/pubspec.yaml | 0.2.1 | Candidato a integración mediante adaptador y pruebas nuevas |
| mi_sueldo_mx/packages/laboral_backend/lib/calculadora_laboral_mexico.dart | API LaborEngine(Parameters).calculate | Dart puro; módulos y estados independientes |
| mi_sueldo_mx/packages/laboral_backend/lib/src/payroll.dart | ISR, cuotas obreras, neto | No contiene cálculo patronal completo |
| mi_sueldo_mx/packages/laboral_backend/audit/AUDIT_REPORT.md | Auditoría histórica de 2026-10-05 | Reporta 463 pruebas y limitación de integración a pruebas; no acredita aptitud comercial completa |

Revisados también README y contrato del original, README de la copia corregida y puntos de entrada/cálculo. No confundir las 463 pruebas históricas reportadas con pruebas ejecutadas ahora. No copiar el backend sin fijar versión y hash y comprobar regresiones.

## Reutilización y brechas

| Componente | Estado revisado | Plan |
| --- | --- | --- |
| ISR ordinario | Mensual con acumulados y aislado 7/15 días dentro del contrato | Reutilizar con sus controles y parámetros vigentes |
| Subsidio al empleo | Parte del ISR, sujeto a datos y vigencias | Conservar estados; no aplicar un descuento universal |
| IMSS del trabajador | Cuotas obreras y SBC reportado/estimado en escenarios admitidos | Reutilizar; no llamarlo cuota patronal |
| Neto | Bloquea neto ante deducciones desconocidas en v0.2.1 | Mostrar subtotal y qué falta; desconocido no significa cero |
| Prestaciones | Aguinaldo, vacaciones y prima dentro del alcance documentado | Usar para presupuesto; provisión no equivale a pago fiscal |
| Cuotas patronales, retiro/cesantía e Infonavit patronal | Costo patronal integral no implementado | Nuevo módulo validado o captura documentada explícita |
| Impuesto estatal sobre nómina | No implementado | Entidad federativa, base, tasa, vigencia y reglas verificadas; sin tasa nacional única |
| Extraordinarios, ajuste anual, incidencias y salario variable/mixto | Fuera del alcance habilitado | Mostrar límite; no enviar como nómina ordinaria |
| CFDI, SUA y declaraciones | Sin emisión/conciliación completa | Fuera de MVP; no presentar la salida como comprobante fiscal |

El catálogo revisado habilita 2026. Una fecha de 2027 exige catálogo y reglas verificados para ese ejercicio; no extender fechas ni repetir tablas automáticamente. Elegir jurisdicción antes de desarrollar el impuesto estatal. No se valida en esta entrega ninguna tasa nueva.

## Identidades para evitar duplicaciones

Neto = bruto pagado − ISR retenido − cuotas obreras − otras deducciones confirmadas, sujeto al resultado del motor.

Costo laboral del periodo = remuneración bruta devengada + cargas a cargo del patrón + provisiones incrementales de prestaciones + otros beneficios a cargo del negocio.

ISR y cuotas descontadas al empleado ya están dentro del bruto: no sumarlos otra vez al costo patronal. Conciliar neto entregado y retenciones por enterar en flujo de efectivo, separado del gasto devengado. Para cuotas asumidas por el patrón aplicar su regla específica y evitar duplicar el componente.

No sumar un sueldo completo de vacaciones encima de un sueldo mensual que ya paga esos días; distinguir prima y costos incrementales de reemplazo. Una provisión consumida al pagar aguinaldo no crea un segundo gasto del mismo concepto. Costos fijos de plantilla alimentan el equilibrio una sola vez; mano de obra incremental por unidad se clasifica variable, con origen y reparto visibles.

Ejemplo exclusivamente aritmético: bruto $10000, retenciones totales $1000, cargas patronales informadas $2000 y provisiones incrementales $500: neto $9000, costo laboral $12500. No $13500. Las cifras no representan tarifas fiscales.

## Modo presupuesto y modo cálculo

- Presupuesto: permite capturar cargas patronales documentadas o supuestos visibles, sin afirmar cálculo fiscal validado.
- Cálculo: usa motor y catálogo versionados; distingue calculado, estimado, incompleto y no soportado.
- Si falta un componente material del costo patronal, el total se etiqueta parcial/estimado y el equilibrio hereda esa advertencia.
- El usuario puede confirmar un importe de fuente externa; se guarda su procedencia, fecha y alcance sin convertirlo en un resultado del motor.

## Datos y seguridad

Entidades nuevas: plantilla de puesto, empleado, relación salarial versionada, periodo de nómina, concepto de percepción/deducción/carga patronal, acumulados fiscales, provisión, cálculo con copia de parámetros, asignación a gasto y evento de auditoría. Identificador de origen para impedir nómina duplicada en gastos.

Guardar solo datos necesarios; ocultar información salarial en exportaciones generales. Exportación de personal independiente y explícita. No registrar datos personales en logs técnicos. Respaldos con datos de personal requieren protección y aviso de contenido; estrategia de cifrado y acceso local deberá definirse antes de implementar.
