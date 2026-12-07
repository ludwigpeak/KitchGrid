# Próxima versión — monetización

Solicitud registrada el 7 de diciembre de 2026. Número de versión pendiente de confirmar. Requisitos planeados; no implementados ni activados en 0.0.1.

## Checklist

- [ ] MON-01 Configurar AdMob con el App ID y las unidades publicitarias reales de KitchGrid; mantener IDs de prueba durante desarrollo.
- [ ] MON-02 Mostrar un banner en la parte superior de Inicio, debajo del encabezado y sin cubrir controles ni contenido.
- [ ] MON-03 Incorporar anuncios intersticiales de video en transiciones entre pantallas. Definir ubicaciones y frecuencia antes de activarlos; usar pausas naturales, conservar formularios y no bloquear la navegación si el anuncio falla o no está disponible. No se ofrece recompensa por verlos.
- [ ] MON-04 Añadir una compra integrada no consumible «Quitar anuncios», mediante Google Play Billing. Precio y producto pendientes de configurar.
- [ ] MON-05 Tras una compra válida, desactivar tanto el banner como los intersticiales. Permitir recuperar la compra con la cuenta de Google Play y gestionar cancelaciones, compras pendientes, reembolsos y revocaciones sin perder datos del negocio.
- [ ] MON-06 Resolver consentimiento y opciones de privacidad cuando correspondan; revisar app-ads.txt, política de privacidad y declaraciones de Play antes del lanzamiento.
- [ ] MON-07 Probar compra, restauración, anuncios de prueba, ausencia de conexión, fallo de carga y navegación con formularios abiertos; verificar que no se soliciten anuncios para compradores con derecho vigente.

## Decisiones por concretar

Precio de la compra, IDs de AdMob, identificador del producto de Play, frecuencia máxima y transiciones que admiten anuncios. El formato intersticial se evaluará con los formatos disponibles de AdMob; todavía no se garantiza que todas las creatividades servidas sean video.

La compra quita publicidad; no se ha solicitado restringir funciones de recetas, costeo o nómina detrás de un pago. El texto «video en transiciones» se registra como intersticial, sin asumir que deba mostrarse en cada cambio de pestaña.
