# Mebabl Commerce SDK for Flutter


- Package: `mebabl_commerce`
- Version: `2.0.1`
- Dart SDK: `>=3.8.0 <4.0.0`
- Core dependency: `mebabl_core: ^1.4.0`



`mebabl_commerce` is the Flutter SDK for the Babilo Commerce API. Version `2.0.0` aligns product galleries with Media V1, inventory operations with the idempotent warehouse ledger, and return receipt with inventory disposition. It targets the commercial backend contract after Phases 1–41.

- Package: `mebabl_commerce`
- Version: `2.0.0`
- Dart SDK: `>=3.8.0 <4.0.0`
- Core dependency: `mebabl_core: ^1.3.0`
- Multipart transport: `dio: ^5.11.1` (uses the shared `MebablCore` HTTP client)
- License: see `LICENSE`

## Merchant verification and independent delivery drivers (1.4.0)

The SDK includes authenticated Application User methods for merchant verification submission/status, delivery-driver application/status/availability, store driver lookup, shipment assignment, assignment acceptance/rejection/cancellation, and active store assignment listing. Driver assignment uses the existing Commerce shipment lifecycle; it does not replace `ShippingCarriers` or create a second shipment model.

Required private Storage paths (extend the Project's existing active Storage Security Rules; do not replace existing social rules):

- `commerce/merchant-verification/**`
- `commerce/driver-verification/**`
- `commerce/delivery-proofs/**`

The UI overlay supplied with this release selects image files only. Backend and SDK accept private PDF/JPEG/PNG/WebP evidence up to 10 MB. Use a document picker in clients that need PDF uploads. Driver availability and dispatch v1 are application-wide; regional/zone eligibility and automatic nearest-driver matching are not included.


## Authentication and trust boundaries

The SDK reuses the application's single initialized `MebablCore` instance. It does not create another HTTP client or store secrets.

| Operations | Auth mode |
|---|---|
| Storefront stores, categories, catalog, promotions, variants, videos | Application |
| Cart, order, payment, refund, returns, exchanges | User |
| Shipping setup, shipping quote, shipments and delivery proof | User; backend checks store membership and permissions |
| Tax rules, invoices, credit notes, reviews and merchant operations | User; backend checks its own resource and role policies |
| Marketplace search | Application |
| Listing submission, customer disputes and merchant operations | User |
| Analytics | User |

This SDK is not the Developer Console client. Platform-wide operations such as Marketplace policy, global moderation, platform commission governance, carrier credential administration and application-wide reporting must use the Developer Console's Developer JWT endpoints. Never place Developer access tokens or API secrets in a Flutter application.

A User JWT does not automatically grant merchant permissions. The backend authorizes each store, order, warehouse, shipment and operation using the signed-in user's membership and permission set.

## Buyer and merchant account onboarding

The current backend registration contract creates an ordinary Application User and assigns the default application role `user`. It does **not** accept a `Buyer`, `Merchant`, or store-team role in the registration request. The app's Buyer/Merchant choice is therefore an onboarding path, not a client-selected security role.

- **Buyer:** register the normal Application User and use customer capabilities such as cart, checkout, addresses and own orders.
- **Merchant:** register the same normal Application User, submit a merchant verification request with private identity and business documents through `submitMerchantVerification(...)`, and wait for Developer Console approval. Only after the backend reports `Approved` should the app call `createMerchantStore(...)`. The backend independently enforces this gate and then makes that user the store owner (`Owner`); store status is still governed by Marketplace settings (`Active` or `PendingApproval`).
- **Existing store member:** after sign-in, call `getMyStores()`. The returned memberships contain the actual store role and store status. Do not infer merchant access from a profile label or from the generic Application User JWT role.

The backend's store-team roles are `Manager`, `Catalog`, `Inventory`, `Orders`, `Fulfillment`, `Courier` and `Staff`. These are assigned to an already-existing Application User by the store owner or an authorized manager; they are not account-registration choices. The SDK accepts a Project `accountId` for membership. The current backend request DTO retains `UserId` as its wire property name, but resolves that value against `Accounts.Id`; no Application-user projection is exposed by the SDK.

The app should use the returned membership role/status only for presentation and workspace selection. Every sensitive action must still be sent to the backend, which remains the authority for store ownership, status and effective permissions.

## Backend contract (Phases 1–41)

The SDK routes and request shapes are aligned with the current `SdkCommerce*Controller` contracts:

- Storefront reads use the Application token (`ApplicationCatalogRead`); reviews, cart, checkout, shipping setup, merchant actions, taxes, invoices, refunds and delivery proof use the Application User token.
- Marketplace search uses the Application token; listing submission and customer disputes use the User token.
- Checkout, payment, refund and return-refund idempotency keys are limited to 100 characters. Product and variant inventory adjustments require idempotency keys up to 160 characters; warehouse transfers require keys up to 200 characters. Return receipt must include every approved return item exactly once, with the approved quantity, condition, and one of `NotTracked`, `Restock`, `Quarantine`, or `Discard`. Quarantined items are resolved later with `Restock` or `Discard`.
- Merchant-order shipment creation uses `carrier`, tracking details and `assignedCourierAccountId`. The separate shipping shipment endpoint uses `merchantOrderId`, `carrierId` or `carrierName`, `weightGrams` and `scheduledDeliveryAtUtc`.
- Tax rules created from the User SDK must include `merchantStoreId`. Platform-wide tax governance remains a Developer Console operation.
- Review attachments send exactly `storedFileId` and `mediaType`; `mediaType` is `Image` or `Video`. Files must already be uploaded and owned by the current user. Product gallery images use the product-specific Media V1 upload flow described below; they do not use `StoredFileId`.
- Carrier webhooks are server-to-server only. The mobile SDK does not expose webhook ingestion or Developer Console carrier-secret rotation.
- The PDF helper returns a protected endpoint only. It does not claim to download PDF bytes because the Core HTTP surface used here does not expose a documented binary response mode.

The Developer Console uses the Developer JWT through its same-origin Next.js API proxy. Do not reuse SDK User JWT methods for Developer operations, and do not place Developer tokens or carrier webhook secrets in a Flutter app.

## Installation and initialization

Use a local path dependency while developing:

```yaml
dependencies:
  mebabl_core: ^1.3.0
  mebabl_commerce:
    path: ../mebabl_commerce
```

Initialize Core and Authentication once, then share the same Core instance with Commerce:

```dart
final core = await MebablCore.initialize();
final auth = MebablAuthService(core: core);
await auth.initialize();

final commerce = MebablCommerceService(core: core);
```

Do not initialize `MebablCore` again inside a feature or screen. The same instance must hold the active Application configuration and the authenticated customer User session.

## Storefront catalog

```dart
final stores = await commerce.getStores(page: 1, pageSize: 24);
final store = await commerce.getStore('store-slug');
final categories = await commerce.getCategories(store.id);

final page = await commerce.getProductPage(
  storeId: store.id,
  search: 'phone',
  sort: 'PriceAsc',
  page: 1,
  pageSize: 24,
);

final product = await commerce.getProduct(page.items.first.id);
final promotions = await commerce.getStorePromotions(store.id);
```

### Product variants

Variant products must be selected before adding them to the cart:

```dart
final catalog = await commerce.getProductVariants(product.id);

final selectedVariant = catalog.variants.firstWhere(
  (variant) => variant.options.any((option) => option.value == '128 GB'),
);

final cart = await commerce.addToCart(
  productId: product.id,
  productVariantId: selectedVariant.id,
  quantity: 1,
);
```

The server remains authoritative for price and stock. Do not calculate a final checkout amount from values cached in the app.

### Product videos and images

```dart
final videos = await commerce.getProductVideos(product.id);
final videoUrl = commerce.getProductVideoContentUrl(
  productId: product.id,
  mediaAssetId: videos.first.mediaAssetId,
);
final posterUrl = commerce.getProductVideoPosterUrl(
  productId: product.id,
  mediaAssetId: videos.first.mediaAssetId,
);
```

Each product exposes `images` with `mediaAssetId`, `sortOrder`, optional variant association, alt text, dimensions and generated rendition paths. Use `commerce.resolveCommerceMediaUrl(image.thumbnailUrl!)` or `commerce.getProductImageUrl(productId: product.id, mediaAssetId: image.mediaAssetId, variant: 'ImageLarge')` to obtain an absolute display URL. Product-image content is served through the public, rate-limited Commerce image endpoint only while the product is published and its store is active.

## Cart, order and payment

```dart
final cart = await commerce.getCart();

final updatedCart = await commerce.addToCart(
  productId: product.id,
  productVariantId: selectedVariant.id, // omit for a non-variant product
  quantity: 2,
);

final address = (await commerce.getCustomerAddresses()).first;
final orderId = await commerce.checkout(
  addressId: address.id,
  paymentMethod: 'Online',
  idempotencyKey: checkoutAttemptId,
);

// Checkout creates the order; a provider session initiates online payment.
final session = await commerce.createPaymentSession(
  orderId: orderId,
  provider: 'YOUR_ENABLED_PROVIDER_CODE',
  idempotencyKey: checkoutAttemptId,
);

if (session.checkoutUrl != null) {
  // Open the provider checkout URL using the host app's approved flow.
}
```

Do not treat checkout or a created payment session as successful payment. Wait for the backend/provider-confirmed payment status. Keep the same idempotency key when retrying the same logical payment-session request. `getPaymentProviders()` returns provider records (`providerCode`, `displayName`, `isSandbox`), not provider-name strings. Marketplace orders are created through `checkout()` and online payments use the explicit payment-session operation.

## Refunds, returns and exchanges

The SDK exposes the payment/refund/return routes:

- `getPaymentProviders`, `createPaymentSession`, `getPaymentAttempts`
- `getMyRefunds`, `getStoreRefunds`, `requestRefund`
- `retryProviderRefund`, `completeManualRefund`
- `requestReturn`, `getMyReturns`, `getStoreReturns`
- `reviewReturn`, `markReturnReceived` (requires every return line and its inventory disposition), `resolveReturnQuarantine`
- `requestReturnRefund`, `requestExchangeAdjustmentRefund`
- `linkExchangeReplacementOrder`, `confirmExchangeAdjustmentPayment`, `completeExchange`
- `importSettlement`, `getSettlements`

Refund and settlement operations are permission-sensitive. Use them only in the merchant workflow authorized by the backend. A refund request is not a completed refund; check the returned refund status and rely on the backend's reconciliation flow. Purchase order quantities and warehouse transfer quantities are validated as positive whole units by the SDK before the backend applies its own validation.

When the returned goods physically arrive, provide one receipt entry for every approved return line. Choose `restock` only for saleable stock, `quarantine` for goods that need inspection, `discard` for goods that cannot be resold, and `notTracked` for products whose inventory is not tracked:

```dart
await commerce.markReturnReceived(
  returnId: returnId,
  items: [
    CommerceReturnReceiptItemInput(
      returnItemId: returnItemId,
      receivedQuantity: 1,
      receivedCondition: 'Sealed',
      inventoryDisposition: ReturnInventoryDisposition.restock,
    ),
  ],
);

// After inspecting a quarantined line:
await commerce.resolveReturnQuarantine(
  returnItemId: returnItemId,
  resolution: ReturnInventoryResolution.restock,
);
```

## Shipping and delivery

The shipping methods match the current SDK routes:

- `getShippingCarriers`, `createShippingCarrier`
- `getShippingZones`, `configureStoreCarrier`
- `createShippingZone`, `createShippingRate`, `getShippingQuote`
- `createShipment(merchantOrderId:, carrierId: or carrierName:, weightGrams:, scheduledDeliveryAtUtc:)`, `getShipmentTracking`, `setShipmentLabel`
- `rescheduleShipment`, `failShipment`
- `createDeliveryOtp`, `completeShipmentDelivery`

A shipment can be created only for an eligible merchant order and a user with the required store permission. Delivery proof requires the corresponding `delivery.proof` permission and valid proof material. Photo/signature fields must reference StoredFile IDs already uploaded through the authorized Storage/Media flow. Do not put a carrier webhook token into the mobile application. Carrier webhooks are server-to-server requests to `/api/webhooks/shipping/{carrierId}/events` and are not exposed as a Flutter SDK method.

## Taxes, invoices and credit notes

- `createTaxRule` (requires `merchantStoreId`, because the current User API only creates store-scoped tax rules)
- `createInvoice`
- `getOrderInvoices`
- `createCreditNote`
- `getInvoicePdfEndpoint`
- `downloadInvoicePdf`

`getInvoicePdfEndpoint()` returns the protected absolute endpoint URL for integrations that need it. Use `downloadInvoicePdf(invoiceId)` for a typed `Uint8List` download through the shared Core HTTP client with the current User JWT. The endpoint is not public and must not be opened anonymously.

Credit notes can only be issued for refunds/invoices that meet backend validation rules. The backend reconciliation worker may issue credit notes after successful refunds; clients should refresh invoice/credit-note state rather than assume a client-side action completed the accounting process.

## Reviews

```dart
final reviewId = await commerce.createReview(
  orderItemId: purchasedOrderItemId,
  rating: 5,
  title: 'Excellent',
  body: 'Arrived as described.',
  mediaInputs: [
    CommerceReviewMediaInput(
      storedFileId: storedFileId,
      mediaType: 'Image',
    ),
  ],
);

final reviews = await commerce.getProductReviews(
  productId: product.id,
  page: 1,
  pageSize: 20,
);

final statistics = await commerce.getProductReviewStatistics(product.id);
```

The backend verifies purchase eligibility, duplicate review constraints, media ownership and moderation permissions. Use the typed `mediaInputs: [CommerceReviewMediaInput(storedFileId: ..., mediaType: 'Image')]`; accepted `mediaType` values are exactly `Image` or `Video`. Attachments must first be uploaded using the authorized Storage/Media SDK. Reply and moderation methods are not a bypass for merchant roles.

## Merchant operations

The SDK also exposes store-member workflows:

- Branches, warehouses, suppliers, purchase orders and audit logs.
- Create branch, warehouse, supplier and purchase order.
- Receive a purchase order.
- Transfer stock between warehouses (requires an idempotency key).
- Set a store role permission.

Example:

```dart
final purchaseOrderId = await commerce.createMerchantPurchaseOrder(
  storeId: storeId,
  warehouseId: warehouseId,
  supplierId: supplierId,
  currency: 'IQD',
  items: [
    {
      'productId': product.id,
      'productVariantId': selectedVariant.id,
      'quantity': 10,
      'unitCost': 12500,
    },
  ],
);
```

Use role-appropriate accounts and never assume that a successful HTTP authentication means that the user has inventory, purchasing or fulfillment permission.

## Marketplace and analytics

The SDK exposes storefront Marketplace search, listing submission, customer dispute opening/resolution, and the authenticated analytics dashboard:

```dart
final results = await commerce.searchMarketplace(
  query: 'wireless headphones',
  page: 1,
  pageSize: 30,
);

final analytics = await commerce.getAnalyticsDashboard(
  fromUtc: DateTime.now().toUtc().subtract(const Duration(days: 30)),
  toUtc: DateTime.now().toUtc(),
);
```

Application-wide Marketplace settings, review/listing moderation and platform commission policy are Developer Console operations, not customer SDK functions.

## Error handling and production notes

- Input validation throws `ArgumentError` before a request when obvious values are invalid.
- Unexpected response payloads throw `FormatException`.
- HTTP and transport exceptions are passed through from `MebablCore`; handle them at the app boundary and show safe user-facing errors.
- Use backend-returned identifiers and final totals. Never trust cached prices, tax, shipping, stock or commission values for checkout.
- Do not log payment tokens, webhook secrets, OTPs, access tokens, stored-file private URLs or payment provider responses containing sensitive fields.
- Keep idempotency keys persistent across retries of the same operation.
- Re-fetch cart, order, shipment, inventory and refund state after mutations when the UI needs authoritative state.

## Compatibility

Version `2.0.0` requires `mebabl_core ^1.3.0` and `dio ^5.11.1`. It exposes the customer and merchant Commerce SDK routes from the backend after Phases 1–41. Developer Console routes under `/api/projects/**` and `/api/developers/**` are deliberately outside this SDK because they require Developer authentication.

For the API/DTO contract, consult the backend source and the version's `CHANGELOG.md`.


## Merchant catalog management (SDK 2.0.0)

The merchant workspace now uses SDK methods for every Commerce operation. Flutter screens should not call `commerce.core.http` or construct `/api/sdk/commerce/...` URLs themselves.

```dart
final stores = await commerce.getMyStores();
final store = stores.firstWhere((item) => item.isActive);

final products = await commerce.getMerchantProducts(
  storeId: store.id,
  page: 1,
  pageSize: 50,
);

final productId = await commerce.createMerchantProduct(
  storeId: store.id,
  name: 'Phone',
  price: 125000,
  currency: store.currency,
  stockQuantity: 12,
  sku: 'PHONE-001',
  trackInventory: true,
);

final categoryId = await commerce.createMerchantCategory(
  storeId: store.id,
  name: 'Phones',
  slug: 'phones',
);

await commerce.updateMerchantProduct(
  storeId: store.id,
  productId: productId,
  name: 'Phone 128 GB',
  price: 135000,
  currency: store.currency,
  stockQuantity: 12,
  isActive: true,
  categoryId: categoryId,
);

await commerce.submitProductListing(
  storeId: store.id,
  productId: productId,
);
```

### Product images (Media V1)

Product images are uploaded using the product-specific endpoint. The SDK sends multipart field `file` through the shared Core HTTP client; the backend enforces JPEG/PNG/WebP/GIF signatures and a 20 MB limit, stores the original as private Media V1 content, and returns HTTP 202. Wait for `Ready`, then attach the `mediaAssetId` to the product gallery:

```dart
final upload = await commerce.uploadMerchantProductImage(
  storeId: storeId,
  productId: productId,
  bytes: await imageFile.readAsBytes(),
  fileName: imageFile.name,
);

final media = await commerce.waitForMediaAssetReady(
  mediaAssetId: upload.mediaAssetId,
  timeout: const Duration(seconds: 45),
);

await commerce.attachMerchantProductImage(
  storeId: storeId,
  productId: productId,
  mediaAssetId: upload.mediaAssetId,
  sortOrder: 0,
  altText: 'Phone front view',
);

final images = await commerce.getMerchantProductImages(
  storeId: storeId,
  productId: productId,
);
final displayUrl = commerce.resolveCommerceMediaUrl(images.first.contentUrl!);
```

Use `updateMerchantProductImage` to change alt text/order and `removeMerchantProductImage` to remove the product-gallery link. Removing a link does not delete the underlying MediaAsset. Storefront catalog responses include the ready image renditions, while the public content endpoint serves them only for active, published products and active stores. Do not upload product images through generic Storage or attach `StoredFileId`.

### Product options and variants

```dart
final optionId = await commerce.createMerchantProductOption(
  storeId: storeId,
  productId: productId,
  name: 'Color',
  values: const [
    MerchantProductOptionValueInput('Black', position: 0),
    MerchantProductOptionValueInput('White', position: 1),
  ],
);

final catalog = await commerce.getMerchantProductVariants(
  storeId: storeId,
  productId: productId,
);

final blackValueId = catalog.options
    .firstWhere((option) => option.id == optionId)
    .values.first.id;

final variantId = await commerce.createMerchantProductVariant(
  storeId: storeId,
  productId: productId,
  sku: 'PHONE-BLK',
  optionValueIds: [blackValueId],
  displayName: 'Black',
  stockQuantity: 5,
  trackInventory: true,
);
```

The SDK also provides option-value editing/removal, variant update/archive, variant-level inventory adjustments/tracking, product-level inventory adjustments and inventory-movement history. Product/variant adjustments require a unique `idempotencyKey` (up to 160 characters); warehouse transfers require one up to 200 characters. The inventory movement model exposes warehouse, reserved and quarantined quantity changes. The backend owns all constraints: option combinations, SKU uniqueness, stock non-negativity, historical preservation and variant-aware checkout.

### Product videos

Commerce owns the product-to-video link; Media V1 owns file upload and processing. Upload a **Private** video with `MebablMediaService`, wait until its asset status is `Ready`, then call `attachMerchantProductVideo`. The product-video backend enforces a 100 MB upload cap, 30-second duration limit, media ownership and a five-video limit. Do not upload product videos as ordinary Storage objects.

The Commerce SDK provides `getMerchantProductVideos`, `attachMerchantProductVideo`, `updateMerchantProductVideo` and `removeMerchantProductVideo`; use Media SDK for upload and readiness polling.

## Customer and merchant order lifecycle (SDK 2.0.0)

The SDK exposes customer order history/tracking/cancellation/delivery confirmation and merchant order listing/details/status, shipment creation, courier shipment listing/status, delivery proof and cash-on-delivery collection. Marketplace products are purchased through `checkout()`.

```dart
final addresses = await commerce.getCustomerAddresses();
final parentOrderId = await commerce.checkout(
  addressId: addresses.first.id,
  paymentMethod: 'CashOnDelivery',
  idempotencyKey: checkoutAttemptKey,
);

final merchantOrders = await commerce.getMerchantOrders(
  storeId: storeId,
  page: 1,
  pageSize: 30,
);
```

## Remaining platform boundary

The SDK covers customer/merchant operations exposed by `SdkCommerce*Controller` endpoints. Developer-only operations such as Marketplace-wide settings, global listing moderation, commission governance and Developer Console analytics are intentionally excluded. They require Developer JWT and belong in the Console, not in a Flutter client.

Store status and promotion status use the backend's `PATCH` routes. The SDK calls those routes through `MebablCore.http.patch`; no backend compatibility alias is required.

## Merchant verification and driver network (1.4.0)

Before creating a store, submit a merchant verification request and attach private Storage file IDs. The backend validates the files, routes the request to the Developer Console moderation endpoints, and only permits `createMerchantStore` after the request is `Approved`. A selected “Merchant” registration path is never treated as verification.

```dart
final verificationId = await commerce.submitMerchantVerification(
  businessType: 'Individual', // or Company
  businessName: 'Babilo Store',
  countryCode: 'IQ',
  city: 'Najaf',
  addressLine: '...',
  contactName: '...',
  contactEmail: 'owner@example.com',
  contactPhone: '+964...',
  documents: [
    MerchantVerificationDocumentInput(
      storedFileId: identityStoredFile.id,
      documentType: 'Identity',
    ),
  ],
);
final status = await commerce.getMyMerchantVerification();
// Call createMerchantStore only after status?.isApproved == true.
```

For companies, include `BusinessRegistration`. For drivers, submit `Identity`; cars and motorcycles also require `DriverLicense` and `VehicleRegistration`, a plate number, and a valid license expiry. Documents must first be uploaded as private Storage files by the current user.

Approved drivers can set `Available`/`Offline`, view assignments, and accept or reject assignment offers. Merchants can list currently available drivers for a store and issue an assignment for a shipment. After acceptance, the existing shipment status and delivery-proof methods remain the source of truth.

Storage security rules must allow authenticated uploads under the Project's active rule document for `commerce/merchant-verification/**` and `commerce/driver-verification/**` in the actual bucket. Keep verification documents private; do not broaden public read access.


## Project Account identifiers (2.0.0)

Merchant team membership is assigned to a Project `Account`, not to an Application-specific user projection. Pass `accountId` to `addMerchantStoreMember`. The current backend request DTO retains the wire property name `UserId`, but the SDK takes a Project `accountId` and maps it to the backend's `Accounts.Id` lookup.

Merchant shipment assignment accepts only `assignedCourierAccountId`, the Project-scoped courier identity.
