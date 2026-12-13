## 4.4.0 - Core 1.6.1 alignment

- Upgrade the minimum Core dependency to the published `mebabl_core ^1.6.1` release.
- Declare the Flutter SDK floor explicitly and keep the Dart 3.8 language floor required by the package source.
- Reconfirm the Commerce boundary: Core owns API transport, request context, URL validation and authentication-mode enforcement; Commerce owns only commerce DTOs and endpoint workflows.
- Keep Application-scoped storefront reads, User-scoped customer/merchant operations, and server-to-server provider/carrier webhooks outside the Flutter SDK.
- No backend migration or schema change is required by this SDK package update.

## 4.3.0 - Commerce & Project Media integration

- Require `mebabl_core ^1.5.1` and route product image, video and protected invoice endpoint resolution through Core's validated HTTP(S) URL resolver.
- Product, variant, product-page and merchant product models resolve backend-relative Media content URLs consistently while preserving absolute signed CDN URLs.
- Keep Commerce as a reference-only Media consumer: Storage uploads/processes/delivers/deletes assets; Commerce attaches `MediaAssetId` references and does not duplicate or own the underlying file.
- Document private product images/videos versus public store logo/banner assets, readiness requirements and backend-enforced media limits.
- Remove unused duplicate Commerce Media models left in the source tree but not exported by the public package API.
- Deprecate the legacy `stockQuantity` argument on product updates; use inventory-ledger adjustment APIs for stock changes.

## 4.2.0

- Make historical verification and driver document media references nullable while retaining new MediaAsset upload requirements.
- Keep legacy StoredFile-backed document records readable without fabricating MediaAsset identifiers.

# Changelog

## 4.1.0 - Commerce Project Media unification

- Migrated reviews, merchant verification documents, driver documents, store branding, shipment labels and delivery proofs to `MediaAssetId`.
- Updated typed DTOs and request payloads to match the unified backend contracts.
- Removed legacy `StoredFileId` and `StorageFileId` SDK contracts.


## 4.0.1 - Analyzer cleanup

- Removed the unused catalog route constant.
- Replaced direct nullable map-entry guards with Dart 3.8 null-aware map values.
- Corrected the dangling library documentation comment.


## 4.0.0 - Unified Project Media integration

- Removed Commerce-owned multipart media uploads; upload, processing, delivery and file deletion now belong to `mebabl_storage`.
- Removed duplicated Commerce MediaAsset/variant models and the duplicate media-details request.
- Removed unused `purchase.dart` and `product_media.dart` models.
- Removed the direct `dio` dependency from Commerce.
- Product image/video APIs now manage only MediaAsset references; unlinking a product image/video does not delete the shared asset.
- Documented remaining backend `StoredFileId` contracts that still require migration before full Project Media coverage.

## 3.0.0 - Backend contract alignment

### Breaking contract cleanup

- Removed `createOrder()` because the backend has no `POST /api/sdk/commerce/orders`; the only marketplace order-creation path is `checkout()`.
- Removed the legacy `purchase()` stub and `Purchase` model. Payment is a distinct lifecycle: checkout creates the order, then `createPaymentSession()` starts a provider attempt.
- Removed Storage-file aliases from the product gallery. Product/variant images now use only Media V1 `mediaAssetId`; review attachments and store branding remain separate Storage resources.
- Removed `storageFileId` and `order` aliases from `attachMerchantProductImage`; use `mediaAssetId` and `sortOrder`.

### Contract correctness

- Centralized Commerce API roots and the main catalog, cart, checkout, address, order, shipment, media and product-gallery resource paths in `CommerceApiRoutes`.
- `getPaymentProviders()` now returns typed `CommercePaymentProvider` values matching `{ providerCode, displayName, isSandbox }`.
- Customer order history/tracking, merchant order list/details, and assigned delivery tasks now return typed DTOs matching the backend records.
- Corrected promotion status mutation to use the backend `PATCH` action.
- Inventory adjustments now require caller-supplied idempotency keys, validate the backend limits (160 characters), enforce per-operation quantity/reason/note bounds, and send the key on every write.
- Added a typed Media V1 asset-details model and `getMediaAsset()` so clients can check asynchronous processing readiness without depending on a non-existent Media SDK package.
- Added tests for numeric Media V1 enum serialization used by the current backend.
- Delivery proof now validates required evidence against the selected proof type and sends the COD amount collected for the individual shipment; receipt-reference validation matches the backend limit.
- Updated examples and tests to use the actual Media V1 gallery contract.

### Compatibility

- Major version bump is intentional because unsupported/deceptive API methods and Storage-ID aliases were removed.
- No backend change or migration is required for this SDK alignment.

## 2.0.2

- Added typed, server-authoritative `getMyStoreAccess()` permissions discovery.
- Corrected store status changes to use the backend `PATCH` route.
- Corrected product image attachment to send `MediaAssetId`, `SortOrder`, and `AltText`.
- Added typed product image gallery listing and update operations.
- Added return-item quarantine resolution (`Restock` / `Discard`) through the backend inventory ledger.
- Added authenticated product image and short-video multipart upload methods with backend size limits.
- Added media-asset-aware storefront and merchant product image models and URL helper.
- Kept deprecated StoredFile-named properties and parameters as compatibility aliases; their values represent Media V1 asset IDs only.

## 1.5.0

- Merchant team membership API now accepts `accountId` as its primary SDK argument.
- Shipment creation accepts `assignedCourierAccountId`; legacy projection parameters remain deprecated for compatibility.
- Updated dependency to `mebabl_core ^1.4.0`.

## 1.4.0

- Added merchant verification application submission and status lookup.
- Added independent delivery-driver application, availability, assignment offers and responses.
- Added typed verification and driver models.
- Store creation remains backend-gated and requires an approved merchant verification.

## 1.3.0

- Added SDK-first merchant store profile and membership operations.
- Added typed merchant product/category models and product CRUD methods.
- Added product option and variant lifecycle methods.
- Added product image and processed product-video attachment methods.
- Added product and variant inventory adjustments, tracking and inventory ledger reads.
- Added customer order tracking/cancellation/delivery confirmation and merchant order fulfillment methods.
- Added merchant promotion management and customer address update/delete methods.
- Added typed models for merchant catalog records and inventory movements.
- Removed the need for product-management UI code to issue Commerce HTTP requests directly.


- Added `createMerchantStore` for authenticated merchant onboarding. The backend assigns the creator the store `Owner` membership and controls approval status.
- Added typed `getMyStores` capability discovery using the backend's current membership role and store status.
- Added the `MerchantStoreMembership` model, including role, status, currency and shipping summary fields.
- Documented the backend boundary: user registration assigns the default `user` role; Buyer/Merchant are onboarding journeys, while store team roles are assigned to existing users inside a store.
- Added model tests for camelCase/PascalCase membership responses and approval-state parsing.

# Changelog

All notable changes to `mebabl_commerce` are documented here.

## [1.2.3] - 2026-12-02

### Fixed

- Added the merchant-aware `checkout` operation using `POST /api/sdk/commerce/checkout`; legacy `createOrder()` remains available only for legacy products without a merchant store.
- Added typed customer delivery-address listing and creation methods required before checkout.
- Added checkout idempotency-key validation to prevent duplicate order creation during retries.

## [1.2.1] - 2026-12-02

### Fixed

- Matched return requests to the backend limits: `Refund`/`Exchange` resolution, a 3–300-character request reason, 1–50 unique order lines, quantity 1–1000, 300-character line reasons, and 1000-character customer notes.
- Capped shipping-zone names at 120 characters and country-code lists at the backend maximum of 100.
- Matched shipping-rate names and inclusive weight bounds to the current Application API handler.
- Kept typed review-media attachments aligned with `storedFileId` and `Image`/`Video` values.
- Kept tax-rule creation scoped to a required merchant store for the User SDK.

### Changed

- Updated package version to `1.2.1` without changing the `mebabl_core ^1.3.0` dependency.

### Compatibility

- No backend migration is required. Developer-only operations remain in the Console and carrier webhooks remain server-to-server.

## [1.2.0] - 2026-12-02

### Added

- Storefront promotion, product variant and product short-video models and reads.
- Variant-aware `addToCart(productVariantId:)`.
- Backend-shaped shipment creation using `carrierId`/`carrierName`, weight and scheduled delivery fields.
- Store-scoped tax-rule creation validation (`merchantStoreId` is required by the current API).
- Payment provider discovery, payment sessions and payment-attempt retrieval.
- Refund, return, exchange and settlement operations.
- Shipping carrier, zone, rate, quote, shipment, tracking and delivery-proof operations.
- Tax-rule, invoice and credit-note methods.
- Invoice PDF protected-endpoint URL helper (binary retrieval must use an authenticated downloader).
- Verified-purchase review, statistics, merchant reply, report and moderation operations.
- Store-member branches, warehouses, suppliers, purchase orders and warehouse transfer operations.
- Marketplace search, listing submission, customer disputes and analytics dashboard.
- Forward-compatible `CommerceJson` payloads for server response records whose DTOs may be extended additively.
- Invoice DTO amount breakdown and line parsing.

### Changed

- Updated package version to `1.2.0`.
- Expanded `Order` and `OrderItem` with tax/discount/shipping/variant details returned by the current backend.
- Updated the deprecated `purchase()` guidance to use explicit provider and idempotency-key payment sessions.
- Documented the separation between customer User JWT operations and Developer Console APIs.
- Added typed review media attachments using the exact backend `storedFileId` and `mediaType` fields.
- Aligned payment/refund idempotency keys to the backend 100-character limit and refund reason to 500 characters.
- Added validation for carrier connection settings, shipping-zone list sizes, rate limits and free-shipping thresholds.

### Compatibility

- Requires `mebabl_core: ^1.3.0`.
- No backend migration is introduced by this SDK update.
- All resource permissions remain enforced by the backend; the SDK does not elevate user permissions.

## [1.1.0] - 2026-12-01

### Added

- Storefront store and product-category models.
- Store listing, store details, and store-category retrieval.
- Paginated product catalog retrieval through `getProductPage`.
- Product search, store/category filters, sorting, and pagination parameters.
- Product image content URL construction using product and storage-file IDs.
- Product DTO parsing for the current storefront response, including variant summaries, price ranges, and image storage IDs.

### Changed

- Updated the `mebabl_core` dependency to `^1.3.0` for explicit authentication-mode selection.
- Storefront catalog reads now use `/api/sdk/commerce/catalog` and Application authentication.
- Cart and order operations use User authentication.
- Cart update uses `PUT` and mutation methods fetch and return the updated cart.
- `createOrder` reads the created order using the ID returned by the create endpoint.

### Fixed

- Product parsing for the current storefront DTO and decimal price values.
- Cart update HTTP method and post-mutation response handling.
- Create-order response handling where the API returns an order ID rather than a complete order DTO.

### Deprecated / Unsupported

- The legacy `purchase(orderId)` method is retained for source compatibility, marked deprecated, and throws `UnsupportedError` because the payment API requires an explicit provider and idempotency key. Use `createPaymentSession()`.

## [1.0.0]

### Added

- Initial commerce SDK release.

### Additional 1.4.0 integration coverage
- Added store-scoped active delivery-assignment retrieval and safe cancellation before pickup.
- Added driver license restoration in the profile DTO for re-submission after a request for information.
- Added verification and driver model tests for API status/document shapes.
