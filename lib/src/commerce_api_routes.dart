/// Canonical route map for the Commerce SDK.
///
/// Keep route roots and resource path construction here. The backend owns the
/// actual policies and resource authorization; this class only prevents route
/// drift between the SDK's customer, catalog, merchant and finance services.
abstract final class CommerceApiRoutes {
  static const String catalog = '/api/sdk/commerce/catalog';
  static const String commerce = '/api/sdk/commerce';
  static const String shipping = '$commerce/shipping';
  static const String finance = '$commerce/finance';
  static const String reviews = '$commerce/reviews';
  static const String marketplace = '$commerce/marketplace';
  static const String catalogProducts = '$catalog/products';
  static const String catalogStores = '$catalog/stores';
  static const String cart = '$commerce/cart';
  static const String cartItems = '$cart/items';
  static const String checkout = '$commerce/checkout';
  static const String customerAddresses = '$commerce/addresses';
  static const String customerOrders = '$commerce/orders';
  static const String myCommerceOrders = '$commerce/my-orders';
  static const String merchantOrders = '$commerce/merchant-orders';
  static const String assignedShipments = '$commerce/shipments/assigned-to-me';
  static const String paymentProviders = '$commerce/payment-providers';
  static const String merchantStores = '$commerce/stores';
  static const String merchantStoresMine = '$merchantStores/mine';
  static const String merchantVerificationApply =
      '$commerce/merchant-verification/apply';
  static const String merchantVerificationMine =
      '$commerce/merchant-verification/mine';
  static const String deliveryDriverApply = '$commerce/drivers/apply';
  static const String deliveryDriverMine = '$commerce/drivers/mine';
  static const String deliveryDriverAvailability =
      '$commerce/drivers/availability';
  static const String myDeliveryAssignments = '$commerce/drivers/assignments';

  static String customerAddress(String addressId) =>
      '$customerAddresses/${Uri.encodeComponent(addressId)}';

  static String cartItem(String itemId) =>
      '$cartItems/${Uri.encodeComponent(itemId)}';

  static String customerOrderTracking(String orderId) =>
      '${customerOrder(orderId)}/tracking';

  static String customerOrderCancellation(String orderId) =>
      '${customerOrder(orderId)}/cancel';

  static String customerOrderConfirmation(String orderId) =>
      '${customerOrder(orderId)}/confirm-delivery';

  static String paymentSession(String orderId) =>
      '${customerOrder(orderId)}/payment-sessions';

  static String paymentAttempts(String orderId) =>
      '${customerOrder(orderId)}/payment-attempts';

  static String merchantOrderShipments(String merchantOrderId) =>
      '${merchantOrder(merchantOrderId)}/shipments';

  static String shipmentDeliveryProof(String shipmentId) =>
      '${shipment(shipmentId)}/delivery-proof';

  static String productVariants(String productId) =>
      '${catalogProduct(productId)}/variants';

  static String productVideos(String productId) =>
      '${catalogProduct(productId)}/videos';

  static String productVideoResource(
    String productId,
    String mediaAssetId,
    String resource,
  ) =>
      '${productVideos(productId)}/${Uri.encodeComponent(mediaAssetId)}/$resource';

  static String productImageContent(String productId, String mediaAssetId) =>
      '${catalogProduct(productId)}/images/${Uri.encodeComponent(mediaAssetId)}/content';

  static String merchantProductImages(String storeId, String productId) =>
      '${merchantProduct(storeId, productId)}/images';

  static String merchantProductImage(
    String storeId,
    String productId,
    String imageId,
  ) =>
      '${merchantProductImages(storeId, productId)}/${Uri.encodeComponent(imageId)}';

  static String merchantProductVideos(String storeId, String productId) =>
      '${merchantProduct(storeId, productId)}/videos';

  static String catalogProduct(String productId) =>
      '$catalog/products/${Uri.encodeComponent(productId)}';

  static String catalogStore(String storeId) =>
      '$catalog/stores/${Uri.encodeComponent(storeId)}';

  static String storefrontStore(String slug) =>
      '$catalog/stores/${Uri.encodeComponent(slug)}';

  static String merchantStore(String storeId) =>
      '$merchantStores/${Uri.encodeComponent(storeId)}';

  static String storeAvailableDrivers(String storeId) =>
      '${merchantStore(storeId)}/available-drivers';

  static String storeDeliveryAssignments(String storeId) =>
      '${merchantStore(storeId)}/delivery-assignments';

  static String shipmentDriverAssignment(String shipmentId) =>
      '${shipment(shipmentId)}/driver-assignment';

  static String cancelShipmentDriverAssignment(
    String shipmentId,
    String assignmentId,
  ) =>
      '${shipmentDriverAssignment(shipmentId)}/${Uri.encodeComponent(assignmentId)}/cancel';

  static String respondToDeliveryAssignment(String assignmentId) =>
      '$myDeliveryAssignments/${Uri.encodeComponent(assignmentId)}/respond';

  static String merchantProduct(String storeId, String productId) =>
      '${merchantStore(storeId)}/products/${Uri.encodeComponent(productId)}';

  static String customerOrder(String orderId) =>
      '$commerce/orders/${Uri.encodeComponent(orderId)}';

  static String merchantOrder(String merchantOrderId) =>
      '$commerce/merchant-orders/${Uri.encodeComponent(merchantOrderId)}';

  static String shipment(String shipmentId) =>
      '$commerce/shipments/${Uri.encodeComponent(shipmentId)}';

  static String storePromotion(String storeId, String promotionId) =>
      '${merchantStore(storeId)}/promotions/${Uri.encodeComponent(promotionId)}';
}
