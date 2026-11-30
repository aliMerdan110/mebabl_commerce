# Mebabl Commerce SDK for Flutter

`mebabl_commerce` is the Flutter client SDK for the commerce storefront and authenticated customer cart/order operations exposed by MebablPlatform.

- **Package:** `mebabl_commerce`
- **Version:** `1.1.0`
- **Dart SDK:** `>=3.8.0 <4.0.0`
- **Dependency:** `mebabl_core: ^1.3.0`
- **License:** MebablPlatform Commercial SDK License (see [`LICENSE`](LICENSE))

## Capabilities in version 1.1.0

### Storefront catalog (Application authentication)

- List storefront stores with pagination.
- Read a store by slug.
- Read categories for a store.
- Retrieve paginated products, optionally filtering by store, category, and search term.
- Select catalog sorting using the API's `sort` parameter (the SDK default is `Newest`).
- Read a product by ID.
- Build a product image content URL from a product ID and storage file ID.
- Parse the current product response, including variant summaries, price ranges, and product image storage IDs.

### Customer cart and orders (User authentication)

- Read the current customer's cart.
- Add a product to the cart.
- Update a cart item's quantity.
- Remove a cart item.
- Create an order from the current cart.
- List the customer's orders with pagination.
- Read an order by ID.

The cart mutation methods return a freshly fetched cart after the mutation. `createOrder()` reads the created order using the ID returned by the create endpoint.

## Not included / important limitations

- **Payment initiation is not supported in 1.1.0.** The deprecated `purchase()` method remains for source compatibility but throws `UnsupportedError`, because the documented API contract supplied for this SDK does not include a supported purchase/payment route.
- Creating an order does not mean that payment has been authorized, captured, or completed.
- This package does not provide a backend, database, hosting, payment-provider integration, or a complete storefront UI. It is a client SDK for the documented API routes below.
- Image URL construction does not itself download or display the image. The returned URL can be passed to the application's image-loading layer. The content endpoint remains subject to backend product/store access checks.

## Requirements

1. Flutter/Dart environment satisfying the constraints in `pubspec.yaml`.
2. A configured MebablPlatform application and reachable API base URL.
3. `mebabl_core` 1.3.x initialized with the application's configuration.
4. Application authentication for catalog operations and a valid signed-in customer session for cart/order operations.
5. Backend routes and DTOs compatible with the endpoint contract in this document.

## Installation

For a local SDK checkout:

```yaml
dependencies:
  mebabl_core: ^1.3.0
  mebabl_commerce:
    path: ../mebabl_commerce
```

Change the path to match your project layout. If the package is distributed through a private package registry, use the version and registry configuration supplied with your commercial entitlement.

Then run:

```bash
flutter pub get
```

## Initialization

Initialize `MebablCore` once using the configuration and authentication flow documented by `mebabl_core`. Pass that same instance to the commerce service:

```dart
import 'package:mebabl_core/mebabl_core.dart';
import 'package:mebabl_commerce/mebabl_commerce.dart';

// `core` is the already initialized MebablCore instance used by the app.
final commerce = MebablCommerceService(core: core);
```

Do not create a separate core instance just for commerce if the application already has an initialized instance and customer session.

## Usage examples

### Load products

```dart
final page = await commerce.getProductPage(
  search: 'phone',
  sort: 'PriceAsc',
  page: 1,
  pageSize: 24,
);

final products = page.items;
```

Optional filters include `storeId`, `categoryId`, and `search`. `page` must be at least 1; `pageSize` must be between 1 and 100.

For applications that only need the product list:

```dart
final products = await commerce.getProducts(
  categoryId: categoryId,
  page: 1,
  pageSize: 24,
);
```

### Stores and categories

```dart
final stores = await commerce.getStores(page: 1, pageSize: 24);
final store = await commerce.getStore('store-slug');
final categories = await commerce.getCategories(store.id);
```

Use the actual store identifier exposed by the returned store model for `getCategories`.

### Product image URL

```dart
final imageUrl = commerce.getProductImageUrl(
  productId: product.id,
  storageFileId: image.storageFileId,
);
```

Use the storage file ID supplied by the product/image data returned by the API. The SDK constructs the URL; the app chooses how to render it.

### Cart operations

```dart
final currentCart = await commerce.getCart();

final cartAfterAdd = await commerce.addToCart(
  productId: product.id,
  quantity: 2,
);

final cartAfterUpdate = await commerce.updateCartItem(
  itemId: cartItem.id,
  quantity: 3,
);

final cartAfterRemove = await commerce.removeCartItem(cartItem.id);
```

Quantities must be greater than or equal to 1. The API identifies cart items by their cart-item ID, not by product ID, for update and removal.

### Create and read orders

```dart
final order = await commerce.createOrder();
final orders = await commerce.getOrders(page: 1, pageSize: 20);
final orderDetails = await commerce.getOrder(order.id);
```

Order operations require a customer User JWT. Confirm the returned order's status with the backend; do not treat order creation as payment confirmation.

## Authentication behavior

The service selects authentication mode per operation:

| Operation group | Auth mode |
|---|---|
| Storefront catalog, stores, categories, product details | `MebablAuthMode.application` |
| Customer cart and orders | `MebablAuthMode.user` |

The SDK relies on the initialized `MebablCore` instance to supply the appropriate configured credentials/tokens. The app must complete the relevant authentication flow before invoking protected customer operations.

## API endpoint contract

| Operation | HTTP endpoint | Auth mode |
|---|---|---|
| List stores | `GET /api/sdk/commerce/catalog/stores` | Application |
| Store details by slug | `GET /api/sdk/commerce/catalog/stores/{slug}` | Application |
| Store categories | `GET /api/sdk/commerce/catalog/stores/{storeId}/categories` | Application |
| Product catalog | `GET /api/sdk/commerce/catalog/products` | Application |
| Product details | `GET /api/sdk/commerce/catalog/products/{productId}` | Application |
| Product image content URL | `GET /api/sdk/commerce/catalog/products/{productId}/images/{storageFileId}/content` | Backend access checks apply |
| Read cart | `GET /api/sdk/commerce/cart` | User |
| Add cart item | `POST /api/sdk/commerce/cart/items` | User |
| Update cart item | `PUT /api/sdk/commerce/cart/items/{cartItemId}` | User |
| Remove cart item | `DELETE /api/sdk/commerce/cart/items/{cartItemId}` | User |
| Create order | `POST /api/sdk/commerce/orders` | User |
| List orders | `GET /api/sdk/commerce/orders` | User |
| Order details | `GET /api/sdk/commerce/orders/{orderId}` | User |

Catalog calls explicitly select Application authentication. Cart and order calls explicitly select User authentication.

## Validation and error handling

The SDK validates required identifiers, pagination values, and quantities before making relevant requests. Invalid values can throw `ArgumentError`. Unexpected API response shapes can throw `FormatException`. HTTP and transport failures are surfaced through the underlying `MebablCore` HTTP client; handle them in the application's error boundary/UI and avoid exposing sensitive server details to end users.

Recommended application behavior:

- Show loading, empty, success, and failure states around asynchronous calls.
- Handle expired customer sessions by using the authentication/refresh flow provided by `mebabl_core`.
- Re-fetch cart/order state when the application needs authoritative server data.
- Never assume a cart mutation or order creation succeeded until the request completes successfully.
- Do not store API secrets or user tokens in source control.

## Compatibility and versioning

This package follows Semantic Versioning (`MAJOR.MINOR.PATCH`). Version 1.1.0 requires `mebabl_core` `^1.3.0` and uses the route contract listed above. Backend route or DTO changes may require a compatible SDK release. Check [`CHANGELOG.md`](CHANGELOG.md) before upgrading.

## Commercial license

Use and redistribution are governed by [`LICENSE`](LICENSE). The SDK may be integrated into licensee applications under the applicable commercial grant, but may not be redistributed or resold as a standalone SDK without prior written authorization. Third-party dependencies remain subject to their own licenses.

## Project repository

https://github.com/aliMerdan110/mebabl_commerce

## Support and commercial inquiries

For support, compatibility questions, or commercial licensing, use the contact channel provided with your MebablPlatform commercial agreement or the project repository.
