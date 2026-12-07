# Changelog

## [2.0.1] - 2026-12-07
## [2.0.0] - 2026-12-07

### Changed

- Aligned product image models and merchant image management with Media V1: MIME-aware multipart upload, MediaAsset readiness polling, `MediaAssetId`, `SortOrder`, alt text and generated image renditions.
- Updated product and variant gallery models from legacy Storage file IDs to typed `ProductImage` records.
- Corrected store-status and promotion-status calls to use the backend `PATCH` routes.
- Made product/variant inventory adjustments and warehouse transfers require idempotency keys.
- Updated inventory movement parsing with warehouse, reserved, idempotency and quarantine ledger fields.
- Updated payment provider discovery to parse provider records returned by the backend.
- Updated return receipt to submit every received return line and its disposition; added quarantine resolution.
- Removed the unsupported legacy `createOrder()` and `purchase()` calls; use merchant-aware `checkout()` and explicit payment sessions.
- Removed the deprecated courier `assignedCourierUserId` SDK parameter; use Project Account identity via `assignedCourierAccountId`.
- Added authenticated invoice PDF byte downloads through the shared Core HTTP client.
- Added Media V1 readiness polling and updated backend contract documentation to Phases 1–41.

### Dependencies

- Requires `mebabl_core: ^1.3.0` and `dio: ^5.11.1`. Multipart uploads use the shared `MebablCore` HTTP client.

### Migration

- No backend database migration is introduced by this SDK release. It targets the already-applied backend Phases 38–41.


## [1.3.0]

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
