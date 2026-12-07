# Pr�xima versi�n - monetizaci�n

Solicitud registrada el 7 de diciembre de 2026. N�mero de versi�n pendiente de confirmar. Requisitos planeados; no implementados ni activados en 0.0.1.

## Checklist

- [ ] MON-01 Configurar AdMob con el App ID y las unidades publicitarias reales de KitchGrid; mantener IDs de prueba durante desarrollo.
- [ ] MON-02 Mostrar un banner en la parte superior de Inicio, debajo del encabezado y sin cubrir controles ni contenido.
- [ ] MON-03 Incorporar anuncios intersticiales de video en transiciones entre pantallas. Definir ubicaciones y frecuencia antes de activarlos; usar pausas naturales, conservar formularios y no bloquear la navegaci�n si el anuncio falla o no est� disponible. No se ofrece recompensa por verlos.
- [ ] MON-04 A�adir una compra integrada no consumible �Quitar anuncios�, mediante Google Play Billing. Precio y producto pendientes de configurar.
- [ ] MON-05 Tras una compra v�lida, desactivar tanto el banner como los intersticiales. Permitir recuperar la compra con la cuenta de Google Play y gestionar cancelaciones, compras pendientes, reembolsos y revocaciones sin perder datos del negocio.
- [ ] MON-06 Resolver consentimiento y opciones de privacidad cuando correspondan; revisar app-ads.txt, pol�tica de privacidad y declaraciones de Play antes del lanzamiento.
- [ ] MON-07 Probar compra, restauraci�n, anuncios de prueba, ausencia de conexi�n, fallo de carga y navegaci�n con formularios abiertos; verificar que no se soliciten anuncios para compradores con derecho vigente.

## Decisiones por concretar

Precio de la compra, IDs de AdMob, identificador del producto de Play, frecuencia m�xima y transiciones que admiten anuncios. El formato intersticial se evaluar� con los formatos disponibles de AdMob; todav�a no se garantiza que todas las creatividades servidas sean video.

La compra quita publicidad; no se ha solicitado restringir funciones de recetas, costeo o n�mina detr�s de un pago. El texto �video en transiciones� se registra como intersticial, sin asumir que deba mostrarse en cada cambio de pesta�a.

