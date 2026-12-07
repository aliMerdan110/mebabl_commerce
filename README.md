# Mebabl Commerce SDK for Flutter

`mebabl_commerce` is the Flutter SDK for the Babilo Commerce API. Version `1.6.0` completes the Media V1 product-gallery contract, exposes server-calculated store permissions, and corrects store status and image attachment HTTP contracts. Versions `1.5.0` and `1.4.0` align Project Account identity, merchant verification and independent delivery-driver onboarding; `1.3.0` aligned the main storefront, checkout, payments, shipping, reviews, returns, merchant operations, Marketplace and analytics APIs.

- Package: `mebabl_commerce`
- Version: `1.6.0`
- Dart SDK: `>=3.8.0 <4.0.0`
- Core dependency: `mebabl_core: ^1.4.0`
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

The backend's store-team roles are `Manager`, `Catalog`, `Inventory`, `Orders`, `Fulfillment`, `Courier` and `Staff`. These are assigned to an already-existing Application User by the store owner or an authorized manager; they are not account-registration choices. The current contract adds members by `UserId` and does not provide an invitation/acceptance workflow.

The app may use membership and effective permission results to show or hide workspace actions. These flags are a UI aid, not an authorization token: every sensitive action is still checked by the backend at execution time.

## Backend compatibility contract (Phases 18–27)

The SDK routes and request shapes are aligned with the current `SdkCommerce*Controller` contracts, including product option/variant management, Media V1 product galleries, multi-store checkout, payment sessions, refunds, returns/exchanges including quarantined-return inventory resolution, shipping and delivery proof, taxation/invoices, reviews, merchant operations, marketplace disputes and analytics:

- Storefront reads use the Application token (`ApplicationCatalogRead`); reviews, cart, checkout, shipping setup, merchant actions, taxes, invoices, refunds and delivery proof use the Application User token.
- Marketplace search uses the Application token; listing submission and customer disputes use the User token.
- Payment-session, refund and return-refund idempotency keys are limited to 100 characters by the backend. Refund reasons are limited to 500 characters. Return requests require `Refund` or `Exchange`, a 3–300-character request reason, 1–50 distinct order lines, quantities from 1–1000, 300-character line reasons, and 1000-character customer notes. Shipping zone and rate names are limited to 120 characters; a zone accepts up to 100 country codes.
- Shipment creation sends `merchantOrderId`, `carrierId` or `carrierName`, `weightGrams` and `scheduledDeliveryAtUtc` using the actual `CreateShipmentCommand` payload.
- Tax rules created from the User SDK must include `merchantStoreId`. Platform-wide tax governance remains a Developer Console operation.
- Review attachments send exactly `storedFileId` and `mediaType`; `mediaType` is `Image` or `Video`. Files must already be uploaded and owned by the current user.
- Carrier webhooks are server-to-server only. The mobile SDK does not expose webhook ingestion or Developer Console carrier-secret rotation.
- The PDF helper returns a protected endpoint only. It does not claim to download PDF bytes because the Core HTTP surface used here does not expose a documented binary response mode.

The Developer Console uses the Developer JWT through its same-origin Next.js API proxy. Do not reuse SDK User JWT methods for Developer operations, and do not place Developer tokens or carrier webhook secrets in a Flutter app.

## Installation and initialization

Use a local path dependency while developing:

```yaml
dependencies:
  mebabl_core: ^1.4.0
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

Images use `getProductImageUrl(productId:, storageFileId:)`. Product image and video content endpoints return media content and support server-side access checks/range delivery as described by the backend.

## Cart, order and payment

```dart
final cart = await commerce.getCart();

final updatedCart = await commerce.addToCart(
  productId: product.id,
  productVariantId: selectedVariant.id, // omit for a non-variant product
  quantity: 2,
);

final order = await commerce.createOrder();

// An order is not a paid order. Choose a provider explicitly and use a
// persistent unique idempotency key for this checkout attempt.
final session = await commerce.createPaymentSession(
  orderId: order.id,
  provider: 'YOUR_ENABLED_PROVIDER_CODE',
  idempotencyKey: checkoutAttemptId,
);

if (session.checkoutUrl != null) {
  // Open the provider checkout URL using the host app's approved flow.
}
```

Do not treat `createOrder()` or a created payment session as successful payment. Wait for the backend/provider-confirmed payment status. Keep the same idempotency key when retrying the same logical payment-session request.

The deprecated `purchase(orderId)` method remains only for source compatibility. It throws `UnsupportedError` because the current payment API requires an explicit provider and idempotency key. Use `createPaymentSession()`.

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

A shipment can be created only for an eligible merchant order and a user with the required store permission. Delivery proof requires the corresponding `delivery.proof` permission and valid proof material. Photo/signature fields must reference StoredFile IDs already uploaded through the authorized Storage/Media flow. Do not put a carrier webhook token into the mobile application. Carrier webhooks are server-to-server requests to `/api/webhooks/shipping/{carrierId}/events` and are not exposed as a Flutter SDK method.

## Taxes, invoices and credit notes

- `createTaxRule` (requires `merchantStoreId`, because the current User API only creates store-scoped tax rules)
- `createInvoice`
- `getOrderInvoices`
- `createCreditNote`
- `getInvoicePdfEndpoint`

`getInvoicePdfEndpoint()` returns the authenticated invoice PDF endpoint. The endpoint requires the current User JWT; it is not a public download URL. Fetch the binary through an authenticated downloader that supplies the Core token. The current Core public HTTP API used by this package does not expose a documented binary `ResponseType.bytes` option, so the SDK intentionally does not pretend that a normal JSON `get()` call downloads PDF bytes.

Credit notes can only be issued for refunds/invoices that meet backend validation rules. The backend reconciliation worker may issue credit notes after successful refunds; clients should refresh invoice/credit-note state rather than assume a client-side action completed the accounting process.

## Reviews

```dart
final reviewId = await commerce.createReview(
  orderItemId: purchasedOrderItemId,
  rating: 5,
  title: 'Excellent',
  body: 'Arrived as described.',
  media: [
    {'storedFileId': storedFileId, 'mediaType': 'Image'},
  ],
);

final reviews = await commerce.getProductReviews(
  productId: product.id,
  page: 1,
  pageSize: 20,
);

final statistics = await commerce.getProductReviewStatistics(product.id);
```

The backend verifies purchase eligibility, duplicate review constraints, media ownership and moderation permissions. For attachments prefer `mediaInputs: [CommerceReviewMediaInput(storedFileId: ..., mediaType: 'Image')]`; accepted `mediaType` values are exactly `Image` or `Video`. Attachments must first be uploaded using the authorized Storage/Media SDK. The legacy `media` JSON parameter remains supported and is now validated against the same wire contract. Reply and moderation methods are not a bypass for merchant roles.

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

Version `1.5.0` requires `mebabl_core ^1.4.0` and exposes the current authenticated customer and merchant Commerce SDK routes from the supplied Phase 1–27 backend source. Developer Console routes under `/api/projects/**` and `/api/developers/**` are deliberately outside this SDK because they require Developer authentication.

For the API/DTO contract, consult the backend source and the version's `CHANGELOG.md`.


## Merchant-aware checkout

The normal cart operations (`getCart`, `addToCart`, `updateCartItem`, and
`removeCartItem`) continue to use the existing cart endpoints. For products
owned by merchant stores, finalize the cart with `checkout`, not the legacy
`createOrder()` method. The backend creates one parent order and a separate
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
  stockQuantity: 12,
  isActive: true,
  categoryId: categoryId,
);

await commerce.submitProductListing(
  storeId: store.id,
  productId: productId,
);
```

### Product images

Upload the image with `MebablStorageService` using the authenticated User session and the Project's published Storage Rules. Then attach the returned `StoredFile.id` through Commerce:

```dart
final stored = await storage.uploadFile(
  filePath: image.path,
  path: 'commerce/products/$storeId',
  contentType: 'image/jpeg',
);

final imageLinkId = await commerce.attachMerchantProductImage(
  storeId: storeId,
  productId: productId,
  storageFileId: stored.id,
  order: 0,
);
```

Removing a product-image link is separate from deleting the underlying Storage object. Use `removeMerchantProductImage` for the Commerce relation and use Storage deletion only when the file is no longer referenced. The public image endpoint is `getProductImageUrl` and only serves images while the product and store remain eligible.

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

The SDK also provides option-value editing/removal, variant update/archive, variant-level inventory adjustments/tracking, product-level inventory adjustments and inventory-movement history. The backend owns all constraints: option combinations, SKU uniqueness, stock non-negativity, historical preservation and variant-aware checkout.

### Product videos

Commerce owns the product-to-video link and Media V1 owns file processing. Upload a **Private** product video with `uploadMerchantProductVideo(...)` (the product-scoped endpoint first verifies store catalog permission), then use `MebablMediaService(core: core).get(mediaId: upload.mediaAssetId)` to check that the returned asset status is `Ready` before calling `attachMerchantProductVideo`. The backend enforces a 100 MB upload cap, 30-second duration limit, media ownership and a five-video limit. Do not upload product videos as ordinary StoredFile objects.

The Commerce SDK provides `getMerchantProductVideos`, `attachMerchantProductVideo`, `updateMerchantProductVideo` and `removeMerchantProductVideo`; use Media SDK for upload and readiness polling.

## Customer and merchant order lifecycle (SDK 1.3.0)

The SDK exposes customer order history/tracking/cancellation/delivery confirmation and merchant order listing/details/status, shipment creation, courier shipment listing/status, delivery proof and cash-on-delivery collection. Marketplace products must be purchased with `checkout()` rather than deprecated `createOrder()`.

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

The following endpoints use `PATCH` in the backend while `MebablCore` intentionally exposes `PUT` rather than `PATCH`: store status and merchant promotion status. Apply the included backend compatibility patch, which adds `PUT` aliases to those same controller actions while retaining the existing `PATCH` routes. No command handler or database schema changes are needed.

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


## Project Account identifiers (1.5.0)

Merchant team membership is assigned to a Project `Account`, not to an Application-specific user projection. Pass `accountId` to `addMerchantStoreMember`. The current backend command DTO still names its wire field `UserId`; the SDK maps the Account ID to that legacy DTO field until the backend contract is renamed.

Shipment creation accepts `assignedCourierAccountId` for Project-scoped courier identity. The deprecated `assignedCourierUserId` option is retained only for compatibility with older Application-projection callers. Prefer `assignedCourierAccountId` for new code.

## Product media and store permissions (v1.6.0)

Product media uses **Media V1 `mediaAssetId` values**, not Storage `StoredFile` IDs. The SDK provides `uploadMerchantProductImage` and `uploadMerchantProductVideo` as product-scoped multipart operations; the backend checks store/catalog access, media signatures, size and quota. Wait for the returned Media V1 asset status to become `Ready` (use `MebablMediaService(core: core).get(mediaId: upload.mediaAssetId)`), then call `attachMerchantProductImage(mediaAssetId: ...)` or `attachMerchantProductVideo(mediaAssetId: ...)`. Use `getMerchantProductImages`, `updateMerchantProductImage` and `removeMerchantProductImage` to manage the gallery. Call `getMyStoreAccess(storeId)` to obtain the permission map calculated by the same backend rules that protect merchant operations. Storefront `Product.images` and merchant product `images` expose typed `CommerceProductImage` values, including the `mediaAssetId` and backend content URLs.

`getMyStoreAccess(storeId)` returns the effective server-calculated role, membership state and permission flags. Use `access.can('inventory.manage')` and similar checks to shape the UI, but keep the backend as the authority for every operation. `setMerchantStoreStatus` uses the API's `PATCH` contract.

The package covers storefront catalog and variants, cart and checkout, orders and tracking, merchant catalog and variants, inventory and warehouses, product media, discounts, payment sessions and attempts, refunds, returns and exchanges, shipping and delivery, taxes and invoices, reviews, marketplace submissions and disputes, settlements and analytics. Developer-only marketplace moderation/configuration and carrier webhooks remain outside the end-user Commerce SDK.
