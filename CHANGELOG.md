# Changelog

All notable changes to `mebabl_commerce` are documented in this file.

The package follows [Semantic Versioning](https://semver.org/):

- **MAJOR** for incompatible public API changes.
- **MINOR** for backward-compatible functionality.
- **PATCH** for backward-compatible fixes.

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
- README now documents the current endpoint contract, authentication split, requirements, examples, and payment limitation.
- Replaced the previous MIT notice with a proprietary commercial SDK license. Confirm the commercial terms and applicable jurisdiction before distribution.

### Fixed

- Product parsing for the current storefront DTO and decimal price values.
- Cart update HTTP method and post-mutation response handling.
- Create-order response handling where the API returns an order ID rather than a complete order DTO.

### Deprecated / Unsupported

- The legacy `purchase(orderId)` method is retained for source compatibility, marked deprecated, and throws `UnsupportedError` because the supplied API contract does not expose the legacy purchase route. Payment initiation remains outside this SDK version until the backend payment API contract is available.

## [1.0.0]

### Added

- Initial commerce SDK release.
