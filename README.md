# Babilo Commerce SDK for Flutter

`mebabl_commerce` provides commerce catalog, merchant, checkout, order, payment, fulfilment and marketplace operations. Version `4.4.0` makes Commerce a reference-only consumer of the Project Media lifecycle and resolves all backend media paths through Core. All upload, processing, delivery-link and physical deletion operations belong to `mebabl_storage`. It requires `mebabl_core ^1.6.1`.

- Package: `mebabl_commerce`
- Version: `4.4.0`
- Dart SDK: `>=3.8.0 <4.0.0`
- Core dependency: `mebabl_core: ^1.6.1`
- License: see `LICENSE`

## Merchant verification and independent delivery drivers (1.4.0)

The SDK includes authenticated Application User methods for merchant verification submission/status, delivery-driver application/status/availability, store driver lookup, shipment assignment, assignment acceptance/rejection/cancellation, and active store assignment listing. Driver assignment uses the existing Commerce shipment lifecycle; it does not replace `ShippingCarriers` or create a second shipment model.

All Commerce attachments now reference Project-scoped `MediaAssetId` values. Upload through `mebabl_storage`; Commerce validates ownership, readiness, visibility, media kind, content type and size before creating a reference. Commerce never creates a second copy of the file.

Driver availability and dispatch v1 are application-wide; regional/zone eligibility and automatic nearest-driver matching are not included.


## Authentication and trust boundaries

The SDK reuses the application's single initialized `MebablCore` instance. It does not create another HTTP client or store secrets.
`mebabl_commerce` intentionally does not depend on `mebabl_storage`: the host application composes both domain SDKs with the same Core instance. Commerce owns product/store/media relationships; Storage owns the underlying MediaAsset lifecycle. This prevents a second upload implementation and avoids coupling Commerce to a separate SDK's service layer.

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

The backend's store-team roles are `Manager`, `Catalog`, `Inventory`, `Orders`, `Fulfillment`, `Courier` and `Staff`. These are assigned to an already-existing Application User by the store owner or an authorized manager; they are not account-registration choices. The current contract adds members by `UserId` and does not provide an invitation/acceptance workflow.

The app may use membership and effective permission results to show or hide workspace actions. These flags are a UI aid, not an authorization token: every sensitive action is still checked by the backend at execution time.

## Backend compatibility contract (Phases 18–27)

The SDK routes and request shapes are aligned with the current `SdkCommerce*Controller` contracts, including product option/variant management, Media V1 product galleries, multi-store checkout, payment sessions, refunds, returns/exchanges including quarantined-return inventory resolution, shipping and delivery proof, taxation/invoices, reviews, merchant operations, marketplace disputes and analytics:

- Storefront reads use the Application token (`ApplicationCatalogRead`); reviews, cart, checkout, shipping setup, merchant actions, taxes, invoices, refunds and delivery proof use the Application User token.
- Marketplace search uses the Application token; listing submission and customer disputes use the User token.
- Payment-session, refund and return-refund idempotency keys are limited to 100 characters by the backend. Refund reasons are limited to 500 characters. Return requests require `Refund` or `Exchange`, a 3–300-character request reason, 1–50 distinct order lines, quantities from 1–1000, 300-character line reasons, and 1000-character customer notes. Shipping zone and rate names are limited to 120 characters; a zone accepts up to 100 country codes.
- Shipment creation sends `merchantOrderId`, `carrierId` or `carrierName`, `weightGrams` and `scheduledDeliveryAtUtc` using the actual `CreateShipmentCommand` payload.
- Tax rules created from the User SDK must include `merchantStoreId`. Platform-wide tax governance remains a Developer Console operation.
- Review attachments use `mediaAssetId` and `mediaType` and share the Project Media lifecycle.
- Carrier webhooks are server-to-server only. The mobile SDK does not expose webhook ingestion or Developer Console carrier-secret rotation.
- The PDF helper returns a protected endpoint only. It does not claim to download PDF bytes because the Core HTTP surface used here does not expose a documented binary response mode.

The Developer Console uses the Developer JWT through its same-origin Next.js API proxy. Do not reuse SDK User JWT methods for Developer operations, and do not place Developer tokens or carrier webhook secrets in a Flutter app.

## Installation and initialization

Use a local path dependency while developing:

```yaml
dependencies:
  mebabl_core: ^1.6.1
  mebabl_storage: ^2.1.0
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

The server remains authoritative for price and stock. Do not calculate a final checkout amount from values cached in the app. Product creation may set the opening stock balance; subsequent stock changes must use `adjustMerchantProductInventory(...)` or warehouse receipt/transfer APIs. The legacy `stockQuantity` argument on `updateMerchantProduct(...)` is deprecated and ignored by the backend.

### Product images, videos and store branding

Commerce never uploads, stores or deletes physical files. The application uploads each file once through `mebabl_storage`; Commerce stores only the relationship to the resulting Project `MediaAssetId`.

Product gallery assets must be **private**. The storefront image/video content endpoints are public read endpoints, but the backend verifies that the MediaAsset is currently linked to the requested active product and applies read rate limits. Store logos and banners must be **public** assets; their public delivery links are created through Storage using a Public Application JWT. Do not mark product originals public merely to display them in a catalog.

```dart
final storage = MebablStorageService(core: core);

// Upload the product image once. Private is the Storage default and is required
// by the Commerce product-gallery attachment contract.
var image = await storage.uploadFile(
  filePath: imagePath,
  visibility: MebablMediaVisibility.private,
);
while (!image.isReady) {
  if (image.status.isTerminal) {
    throw StateError('Product image processing did not complete: ${image.status.name}');
  }
  await Future.delayed(const Duration(seconds: 2));
  image = await storage.getMedia(mediaId: image.id);
}

await commerce.attachMerchantProductImage(
  storeId: store.id,
  productId: product.id,
  mediaAssetId: image.id,
  altText: 'Front view',
);

// Commerce returns the product-scoped content URL. It is already absolute and
// can be passed directly to Image.network / your image-loading component.
final refreshedProduct = await commerce.getProduct(product.id);
final imageUrl = refreshedProduct.images.first.contentUrl ??
    commerce.getProductImageContentUrl(
      productId: product.id,
      mediaAssetId: image.id,
    );

// Videos use the same Project Media upload pipeline, but must also meet
// Commerce's 30-second / 100 MB attachment policy.
var videoAsset = await storage.uploadFile(
  filePath: videoPath,
  visibility: MebablMediaVisibility.private,
);
while (!videoAsset.isReady) {
  if (videoAsset.status.isTerminal) {
    throw StateError('Product video processing did not complete: ${videoAsset.status.name}');
  }
  await Future.delayed(const Duration(seconds: 2));
  videoAsset = await storage.getMedia(mediaId: videoAsset.id);
}
await commerce.attachMerchantProductVideo(
  storeId: store.id,
  productId: product.id,
  mediaAssetId: videoAsset.id,
  caption: 'Product demonstration',
);

final videos = await commerce.getProductVideos(product.id);
final videoUrl = videos.first.contentUrl;
final posterUrl = videos.first.posterUrl;
```

The backend accepts product gallery images only after Media processing is `Ready`; supported inputs are JPEG, PNG, WebP and GIF up to 20 MB, with all required image variants generated. Each product or variant supports up to 20 images. Product videos must be private, ready video assets up to 100 MB and 30 seconds, with up to 5 attached videos per product. Commerce validates asset ownership, Project, visibility, media kind, processing status, moderation state, bucket state and size before attaching the reference.

Store branding follows a different trust rule: upload logo/banner assets with `MebablMediaVisibility.public`, then pass their IDs as `logoMediaAssetId` and `bannerMediaAssetId` when creating/updating the store. The backend requires merchant verification to be approved before store creation and enforces the 10 MB image limit. To render store branding, request a short-lived Storage delivery link with the Application token:

```dart
final logo = await storage.uploadFile(
  filePath: logoPath,
  visibility: MebablMediaVisibility.public,
);
// Wait for logo.isReady using the same polling pattern shown above.

final delivery = await storage.createDeliveryLink(
  mediaId: logo.id,
  variantKind: MebablMediaVariantKind.imageMedium,
  authMode: MebablAuthMode.application,
);
final logoUrl = delivery.url.toString();
```

Removing a product image/video attachment removes only that Commerce relationship. It does not delete the shared MediaAsset, which may be referenced by another resource. Delete the MediaAsset through Storage only when no protected references remain. Verification documents, shipment labels, delivery evidence and other private attachments continue to reference Project Media and must use authenticated Storage delivery rather than public URLs.

## Cart, order and payment

```dart
final cart = await commerce.getCart();

final updatedCart = await commerce.addToCart(
  productId: product.id,
  productVariantId: selectedVariant.id, // omit for a non-variant product
  quantity: 2,
);

final orderId = await commerce.checkout(
  addressId: addressId,
  paymentMethod: 'CashOnDelivery',
  idempotencyKey: checkoutKey,
);

// An order is not a paid order. Choose a provider explicitly and use a
// persistent unique idempotency key for this checkout attempt.
final session = await commerce.createPaymentSession(
  orderId: orderId,
  provider: 'YOUR_ENABLED_PROVIDER_CODE',
  idempotencyKey: checkoutAttemptId,
);

if (session.checkoutUrl != null) {
  // Open the provider checkout URL using the host app's approved flow.
}
```

Do not treat checkout completion or a created payment session as successful payment. Wait for the backend/provider-confirmed payment status. Keep the same idempotency key when retrying the same logical payment-session request.

The SDK intentionally exposes no `purchase()` shortcut. A payment attempt is provider-specific and must be created with `createPaymentSession()` after checkout. The backend/provider status remains the only source of truth for payment success.

## Refunds, returns and exchanges

The SDK exposes the payment/refund/return routes:

- `getPaymentProviders`, `createPaymentSession`, `getPaymentAttempts`
- `getMyRefunds`, `getStoreRefunds`, `requestRefund`
- `retryProviderRefund`, `completeManualRefund`
- `requestReturn`, `getMyReturns`, `getStoreReturns`
- `reviewReturn`, `markReturnReceived`
- `requestReturnRefund`, `requestExchangeAdjustmentRefund`
- `linkExchangeReplacementOrder`, `confirmExchangeAdjustmentPayment`, `completeExchange`
- `importSettlement`, `getSettlements`

Refund and settlement operations are permission-sensitive. Use them only in the merchant workflow authorized by the backend. A refund request is not a completed refund; check the returned refund status and rely on the backend's reconciliation flow. Purchase order quantities and warehouse transfer quantities are validated as positive whole units by the SDK before the backend applies its own validation.

## Shipping and delivery

The shipping methods match the current SDK routes:

- `getShippingCarriers`, `createShippingCarrier`
- `getShippingZones`, `configureStoreCarrier`
- `createShippingZone`, `createShippingRate`, `getShippingQuote`
- `createShipment(merchantOrderId:, carrierId: or carrierName:, weightGrams:, scheduledDeliveryAtUtc:)`, `getShipmentTracking`, `setShipmentLabel`
- `rescheduleShipment`, `failShipment`
- `createDeliveryOtp`, `completeShipmentDelivery`

A shipment can be created only for an eligible merchant order and a user with the required store permission. Delivery proof requires the corresponding `delivery.proof` permission and valid proof material. Photo/signature fields require eligible private Project Media assets uploaded through `mebabl_storage`. Do not put a carrier webhook token into the mobile application. Carrier webhooks are server-to-server requests to `/api/webhooks/shipping/{carrierId}/events` and are not exposed as a Flutter SDK method.

## Taxes, invoices and credit notes

- `createTaxRule` (requires `merchantStoreId`, because the current User API only creates store-scoped tax rules)
- `createInvoice`
- `getOrderInvoices`
- `createCreditNote`
- `getInvoicePdfEndpoint`

`getInvoicePdfEndpoint()` returns the authenticated invoice PDF endpoint. The endpoint requires the current User JWT; it is not a public download URL. Fetch the binary through an authenticated downloader that supplies the Core token. Core 1.6.1 remains the shared JSON/API transport; this package intentionally returns the authenticated endpoint rather than pretending that a normal JSON `get()` call downloads PDF bytes. Use a dedicated authenticated binary downloader for the PDF.

Credit notes can only be issued for refunds/invoices that meet backend validation rules. The backend reconciliation worker may issue credit notes after successful refunds; clients should refresh invoice/credit-note state rather than assume a client-side action completed the accounting process.

## Reviews

```dart
final reviewId = await commerce.createReview(
  orderItemId: purchasedOrderItemId,
  rating: 5,
  title: 'Excellent',
  body: 'Arrived as described.',
  media: [
    {'mediaAssetId': mediaAssetId, 'mediaType': 'Image'},
  ],
);

final reviews = await commerce.getProductReviews(
  productId: product.id,
  page: 1,
  pageSize: 20,
);

final statistics = await commerce.getProductReviewStatistics(product.id);
```

The backend verifies purchase eligibility, duplicate review constraints, media ownership and moderation permissions. For attachments use `mediaInputs: [CommerceReviewMediaInput(mediaAssetId: ..., mediaType: 'Image')]`; accepted `mediaType` values are exactly `Image` or `Video`. This route accepts Project Media asset references. The legacy `media` JSON parameter remains supported with the same `mediaAssetId` and `mediaType` shape. Reply and moderation methods are not a bypass for merchant roles.

## Merchant operations

The SDK also exposes store-member workflows:

- Branches, warehouses, suppliers, purchase orders and audit logs.
- Create branch, warehouse, supplier and purchase order.
- Receive a purchase order.
- Transfer stock between warehouses.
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

Version `4.4.0` requires `mebabl_core ^1.6.1` and aligns the customer and merchant Commerce SDK with the Project-scoped backend contracts reviewed from the Phase 53 backend package. Developer Console routes under `/api/projects/**` and `/api/developers/**` are deliberately outside this SDK because they require Developer authentication.

For the API/DTO contract, consult the backend source and the version's `CHANGELOG.md`.


## Merchant-aware checkout

The normal cart operations (`getCart`, `addToCart`, `updateCartItem`, and
`removeCartItem`) continue to use the existing cart endpoints. For products
owned by merchant stores, finalize the cart with `checkout()`, which is the only marketplace order-creation endpoint. The backend creates one parent order and a separate
merchant fulfillment order for each seller.

```dart
final addresses = await commerce.getCustomerAddresses();
final addressId = addresses.first.id; // Or let the customer select/create one.
final orderId = await commerce.checkout(
  addressId: addressId,
  paymentMethod: 'CashOnDelivery',
  idempotencyKey: 'checkout-session-unique-key',
);
```

`createCustomerAddress` creates a delivery address when the customer has none.
Checkout requires an address ID and uses the Application User JWT. The backend
recalculates prices, validates stock, applies promotions, creates seller
fulfillment orders, records the payment method, and clears the cart atomically.
The idempotency key should be reused when retrying an uncertain request.


## Merchant catalog management (SDK 1.3.0)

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
  isActive: true,
  categoryId: categoryId,
);

// Stock is adjusted through the inventory ledger, not the product update DTO.
await commerce.adjustMerchantProductInventory(
  storeId: store.id,
  productId: productId,
  quantityChange: 12,
  reason: 'Restock',
  idempotencyKey: 'restock-${productId}-20261209',
);

await commerce.submitProductListing(
  storeId: store.id,
  productId: productId,
);
```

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

The SDK also provides option-value editing/removal, variant update/archive, variant-level inventory adjustments/tracking, product-level inventory adjustments and inventory-movement history. Inventory adjustments require a caller-generated idempotency key (up to 160 characters); product and variant adjustments use the backend-specific quantity, reason and note limits. The backend owns all constraints: option combinations, SKU uniqueness, stock non-negativity, historical preservation and variant-aware checkout.

### Product videos

Upload a private video through `MebablStorageService`, then query its state with `storage.getMedia(mediaId: ...)`. Once it is `Ready`, attach its `mediaAssetId` with `attachMerchantProductVideo`. The backend enforces the 100 MB upload cap, 30-second duration limit, media ownership and five-video limit. Use `removeMerchantProductVideo` to remove only the product link; delete the MediaAsset through Storage only when it has no remaining references.

The Commerce SDK provides `getMerchantProductVideos`, `attachMerchantProductVideo`, `updateMerchantProductVideo` and `removeMerchantProductVideo`.

## Customer and merchant order lifecycle (SDK 1.3.0)

The SDK exposes customer order history/tracking/cancellation/delivery confirmation and merchant order listing/details/status, shipment creation, courier shipment listing/status, delivery proof (including per-shipment COD collection amount) and cash-on-delivery reconciliation. Marketplace orders are created only with `checkout()`. There is no separate `createOrder()` endpoint in the backend contract.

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

The SDK uses the HTTP verbs declared by the backend, including `PATCH` for store and promotion status. `mebabl_core 1.6.1` exposes the shared HTTP methods and validated URL resolver; no backend compatibility alias is required.

## Merchant verification and driver network (1.4.0)

Before creating a store, submit a merchant verification request with private Project Media assets uploaded through `mebabl_storage`. The backend routes the request to Developer Console moderation and permits `createMerchantStore` only after approval. A selected “Merchant” registration path is never treated as verification.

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
      mediaAssetId: identityMediaAssetId,
      documentType: 'Identity',
    ),
  ],
);
final status = await commerce.getMyMerchantVerification();
// Call createMerchantStore only after status?.isApproved == true.
```

For companies, include `BusinessRegistration`. For drivers, submit `Identity`; cars and motorcycles also require `DriverLicense` and `VehicleRegistration`, a plate number, and a valid license expiry. Driver and merchant documents are stored as private Project Media references; upload them through Storage and pass the resulting `mediaAssetId`.

Approved drivers can set `Available`/`Offline`, view assignments, and accept or reject assignment offers. Merchants can list currently available drivers for a store and issue an assignment for a shipment. After acceptance, the existing shipment status and delivery-proof methods remain the source of truth.

Project Media is the only supported document attachment contract.


## Project Account identifiers (1.5.0)

Merchant team membership is assigned to a Project `Account`, not to an Application-specific user projection. Pass `accountId` to `addMerchantStoreMember`. The current backend command DTO still names its wire field `UserId`; the SDK maps the Account ID to that legacy DTO field until the backend contract is renamed.

Shipment creation accepts `assignedCourierAccountId` for Project-scoped courier identity. The deprecated `assignedCourierUserId` option is retained only for compatibility with older Application-projection callers. Prefer `assignedCourierAccountId` for new code.

## Product media and store permissions (4.0.0)

All file operations belong to `mebabl_storage`. Commerce accepts only Media V1 `mediaAssetId` values when linking product images and videos. The product upload methods and duplicate MediaAsset models have been removed from Commerce. Use `MebablStorageService.uploadFile`, `getMedia` and `deleteMedia`; use Commerce `attach*`, `update*` and `remove*` methods for product relationships. Removing a relationship never deletes the shared asset. Storefront `Product.images` and merchant product `images` expose typed `CommerceProductImage` values, including the `mediaAssetId` and backend content URLs.

All Commerce media relationships use Project Media `MediaAssetId` references; legacy StoredFile contracts have been removed from these workflows.

`getMyStoreAccess(storeId)` returns the effective server-calculated role, membership state and permission flags. Use `access.can('inventory.manage')` and similar checks to shape the UI, but keep the backend as the authority for every operation. `setMerchantStoreStatus` uses the API's `PATCH` contract.

The package covers storefront catalog and variants, cart and checkout, orders and tracking, merchant catalog and variants, inventory and warehouses, product media, discounts, payment sessions and attempts, refunds, returns and exchanges, shipping and delivery, taxes and invoices, reviews, marketplace submissions and disputes, settlements and analytics. Developer-only marketplace moderation/configuration and carrier webhooks remain outside the end-user Commerce SDK.

### Commerce Media unification (4.2.0)

New store branding, review attachments, merchant verification documents, driver documents, shipment labels and delivery proofs use Project Media `MediaAssetId` references through `mebabl_storage`. Historical records may return a null `mediaAssetId`; this preserves records created before the Project Media migration. Legacy `StoredFile` database columns are retained until Phase 9 cleanup and are not used for new SDK writes.
