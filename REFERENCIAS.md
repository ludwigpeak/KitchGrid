# Referencias y alcance de la revisión

## Archivos aportados

- [Provenza 2.1](https://docs.google.com/spreadsheets/d/1bQwPADyApM-J64awfClsgU7ySLSpGXCRg23IgNsMOkU/edit): se revisaron metadatos y rangos de catálogo, almacén, recetas, subrecetas, concentrado y bebidas. No se auditó cada fórmula de todas las pestañas.
- [Costos y almacen.xlsx](https://docs.google.com/spreadsheets/d/1zuCg8cnLOLqAqS4uWbaC5nyFiOm_DMrkTu3dykbFCos/edit): se revisaron los siete nombres de pestañas, rangos principales de recetas y almacén, y fórmulas de base, concentrado y costeo de bebidas hasta fila 1000.
- Adjunto Provenza 1.1.xlsx: no se pudo abrir por fallo de acceso. No afirmar que se auditó.

La revisión comprobó fórmulas y referencias. No verificó código VBA original, Apps Script, disparadores o macros asociadas. La documentación no acredita ausencia de automatizaciones adicionales.

## Hallazgos de Costos y almacen.xlsx

| Referencia | Hallazgo | Tratamiento propuesto |
| --- | --- | --- |
| Base (NO MOVER), filas 699–758 | Incorpora subrecetas/guarniciones desde concentrado | Relaciones por ID y rendimiento explícito |
| COSTEO COPEO Y BOTELLA!G127 | SUM(G121:G123) omite otras líneas con ingredientes debajo | Sumar todas las líneas de entidad |
| COSTEO COPEO Y BOTELLA!P126 | SUM(P120:P122) no incluye todas las líneas siguientes | Sin rangos manuales fijos |
| COSTEO COPEO Y BOTELLA!G129:G130 y P128:P129 | Importe de contingencia multiplicado otra vez por costo | Calcular porcentaje una vez y sumar importe |
| COSTEO COPEO Y BOTELLA, bloque desde fila 108 | Referencias explícitas #REF! | Validar dependencias y no emitir costo válido |
| COSTEO COPEO Y BOTELLA!D88:F88 | Toma costo neto y lo divide entre servicios por botella | Verificar base de unidad antes de costear |
| Almacén, bloques de secos y frescos | Distintas columnas y fórmulas para masa drenada y merma | Normalizar a cantidad aprovechable |

El hallazgo de copeo depende de la unidad del costo recuperado: documenta un riesgo dimensional, no un error monetario cuantificado para todo el catálogo. No se requiere conservar los datos comerciales originales.

## Referencias externas consultadas durante la propuesta

- [Datos abiertos Profeco](https://datos.profeco.gob.mx/index.php): posible fuente complementaria; cobertura y correspondencia pendientes de evaluar.
- [Quién es Quién en los Precios](https://qqp.profeco.gob.mx/): precios informativos y fechados.
- [Sam's Club](https://www.sams.com.mx/content/fin-irresisitible/1330001): referencia consultada sobre variación por ubicación, club y canal.
- [Costco México](https://www.costco.com.mx/aviso-de-privacidad): referencia de catálogo y condiciones de compra en línea.

Estas referencias no acreditan API disponible, permiso de recopilación automatizada ni acuerdos de integración. No se ha importado ningún conjunto de datos externo en esta entrega.

## Revisión local adicional — 0.2.0

Fuentes de código: backend/pubspec.yaml, backend/README.md, backend/docs/contracts.md y backend/lib/src/payroll.dart; mi_sueldo_mx/packages/laboral_backend/pubspec.yaml, README.md, audit/AUDIT_REPORT.md, lib/calculadora_laboral_mexico.dart y lib/src/payroll.dart. La copia corregida declara v0.2.1; la original v0.2.0. El informe histórico limita el dictamen a pruebas y documenta brechas comerciales. No se ejecutó auditoría nueva.

Fuentes oficiales consultadas para delimitar integración: [IMSS SUA](https://www.imss.gob.mx/patrones/sua), [Ley del Seguro Social](https://www.imss.gob.mx/sites/all/statics/pdf/leyes/LSS.pdf) y [SAT Mi nómina](https://wwwmat.sat.gob.mx/aplicacion/26992/realiza-el-calculo-de-tu-nomina-y-genera-la-factura-electronica-en-mis-cuentas). No se transcribieron nuevas tasas ni se verificaron impuestos estatales en esta entrega.
