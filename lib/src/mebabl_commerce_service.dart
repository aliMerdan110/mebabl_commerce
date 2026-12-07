import 'dart:async';

import 'package:mebabl_core/mebabl_core.dart';

import 'package:mebabl_commerce/models/cart.dart';
import 'package:mebabl_commerce/models/customer_address.dart';
import 'package:mebabl_commerce/models/order.dart';
import 'package:mebabl_commerce/models/product.dart';
import 'package:mebabl_commerce/models/product_category.dart';
import 'package:mebabl_commerce/models/product_page.dart';
import 'package:mebabl_commerce/models/merchant_store_membership.dart';
import 'package:mebabl_commerce/models/product_media.dart';
import 'package:mebabl_commerce/models/storefront_store.dart';

/// Commerce client for the Mebabl/Babilo SDK.
///
/// Storefront reads use the application-scoped catalog endpoints. Cart and
/// order operations continue to use the authenticated SDK-user endpoints.
class MebablCommerceService {
  final MebablCore core;

  const MebablCommerceService({required this.core});

  static const String _catalogPath = '/api/sdk/commerce/catalog';
  static const String _commercePath = '/api/sdk/commerce';

  /// Returns the paginated public storefront catalog.
  Future<ProductPage> getProductPage({
    String? storeId,
    String? categoryId,
    String? search,
    String sort = 'Newest',
    int page = 1,
    int pageSize = 24,
  }) async {
    _validatePage(page, pageSize);
    final response = await core.http.get(
      '$_catalogPath/products',
      authMode: MebablAuthMode.application,
      queryParameters: {
        if (storeId != null && storeId.trim().isNotEmpty)
          'storeId': storeId.trim(),
        if (categoryId != null && categoryId.trim().isNotEmpty)
          'categoryId': categoryId.trim(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        'sort': sort,
        'page': page,
        'pageSize': pageSize,
      },
    );

    final payload = _asMap(response.data);
    return ProductPage.fromJson(payload);
  }

  /// Convenience wrapper retained for applications that only need products.
  Future<List<Product>> getProducts({
    String? storeId,
    String? categoryId,
    String? search,
    String sort = 'Newest',
    int page = 1,
    int pageSize = 24,
  }) async {
    final result = await getProductPage(
      storeId: storeId,
      categoryId: categoryId,
      search: search,
      sort: sort,
      page: page,
      pageSize: pageSize,
    );
    return result.items;
  }

  Future<Product> getProduct(String productId) async {
    _validateId(productId, 'productId');
    final response = await core.http.get(
      '$_catalogPath/products/${Uri.encodeComponent(productId)}',
      authMode: MebablAuthMode.application,
    );
    return Product.fromJson(_asMap(response.data));
  }

  Future<List<StorefrontStore>> getStores({
    int page = 1,
    int pageSize = 24,
  }) async {
    _validatePage(page, pageSize);
    final response = await core.http.get(
      '$_catalogPath/stores',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.application,
    );
    return _asList(response.data)
        .map(StorefrontStore.fromJson)
        .toList(growable: false);
  }

  Future<StorefrontStore> getStore(String slug) async {
    final normalized = slug.trim();
    if (normalized.isEmpty) throw ArgumentError.value(slug, 'slug');
    final response = await core.http.get(
      '$_catalogPath/stores/${Uri.encodeComponent(normalized)}',
      authMode: MebablAuthMode.application,
    );
    return StorefrontStore.fromJson(_asMap(response.data));
  }

  /// Creates a merchant store for the currently authenticated Application User.
  ///
  /// The backend makes the caller the store owner and may set the store to
  /// `PendingApproval` when marketplace approval is required. Store roles are
  /// not registration roles; they are scoped to each store membership.
  Future<String> createMerchantStore({
    required String name,
    required String slug,
    required String currency,
    String? description,
    String? contactEmail,
    String? contactPhone,
    num defaultShippingFee = 0,
    num? freeShippingThreshold,
  }) async {
    final normalizedName = name.trim();
    final normalizedSlug = slug.trim().toLowerCase();
    final normalizedCurrency = currency.trim().toUpperCase();
    if (normalizedName.isEmpty || normalizedName.length > 160) {
      throw ArgumentError.value(name, 'name');
    }
    if (!RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(normalizedSlug) ||
        normalizedSlug.length > 180) {
      throw ArgumentError.value(slug, 'slug');
    }
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(normalizedCurrency)) {
      throw ArgumentError.value(currency, 'currency');
    }
    if (defaultShippingFee < 0 ||
        (freeShippingThreshold != null && freeShippingThreshold < 0) ||
        (description?.length ?? 0) > 4000 ||
        (contactEmail?.length ?? 0) > 320 ||
        (contactPhone?.length ?? 0) > 32) {
      throw ArgumentError('Store contact or shipping values are outside their allowed limits.');
    }

    final response = await core.http.post(
      '$_commercePath/stores',
      data: {
        'name': normalizedName,
        'slug': normalizedSlug,
        'currency': normalizedCurrency,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (contactEmail != null && contactEmail.trim().isNotEmpty)
          'contactEmail': contactEmail.trim(),
        if (contactPhone != null && contactPhone.trim().isNotEmpty)
          'contactPhone': contactPhone.trim(),
        'defaultShippingFee': defaultShippingFee,
        if (freeShippingThreshold != null)
          'freeShippingThreshold': freeShippingThreshold,
      },
      authMode: MebablAuthMode.user,
    );
    final payload = _asMap(response.data);
    final id = (payload['id'] ?? payload['Id'])?.toString().trim();
    if (id == null || id.isEmpty) {
      throw const FormatException(
        'The create-store response did not contain a store ID.',
      );
    }
    return id;
  }

  /// Lists the current user's store memberships, including the backend role
  /// and current approval/status value for each store.
  Future<List<MerchantStoreMembership>> getMyStores() async {
    final response = await core.http.get(
      '$_commercePath/stores/mine',
      authMode: MebablAuthMode.user,
    );
    return _asList(response.data)
        .map(MerchantStoreMembership.fromJson)
        .where((store) => store.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<ProductCategory>> getCategories(String storeId) async {
    _validateId(storeId, 'storeId');
    final response = await core.http.get(
      '$_catalogPath/stores/${Uri.encodeComponent(storeId)}/categories',
      authMode: MebablAuthMode.application,
    );
    return _asList(response.data)
        .map(ProductCategory.fromJson)
        .toList(growable: false);
  }

  /// Builds the anonymous, server-rendered Media V1 product-image URL.
  ///
  /// The storefront content endpoint only exposes image renditions linked to
  /// an active, published product. Supported variants are Thumbnail, Preview,
  /// ImageSmall, ImageMedium and ImageLarge.
  String getProductImageUrl({
    required String productId,
    required String mediaAssetId,
    String variant = 'ImageMedium',
  }) {
    _validateId(productId, 'productId');
    _validateId(mediaAssetId, 'mediaAssetId');
    if (!const {
      'Thumbnail', 'Preview', 'ImageSmall', 'ImageMedium', 'ImageLarge',
    }.contains(variant)) {
      throw ArgumentError.value(variant, 'variant');
    }
    final base = core.config.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    return '$base$_catalogPath/products/${Uri.encodeComponent(productId)}'
        '/images/${Uri.encodeComponent(mediaAssetId)}/content?variant=${Uri.encodeQueryComponent(variant)}';
  }

  /// Resolves the relative Media V1 URLs returned on ProductImage DTOs.
  String resolveCommerceMediaUrl(String pathOrUrl) {
    final value = pathOrUrl.trim();
    if (value.isEmpty) throw ArgumentError.value(pathOrUrl, 'pathOrUrl');
    final uri = Uri.tryParse(value);
    if (uri != null && uri.hasScheme) return value;
    final base = core.config.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    return '$base/${value.replaceFirst(RegExp(r'^/+'), '')}';
  }

  /// Retrieves authenticated processing details for an uploaded Media V1 asset.
  Future<MediaAssetDetails> getMediaAssetDetails(String mediaAssetId) async {
    _validateId(mediaAssetId, 'mediaAssetId');
    final response = await core.http.get(
      '/api/sdk/media/${Uri.encodeComponent(mediaAssetId)}',
      authMode: MebablAuthMode.user,
    );
    return MediaAssetDetails.fromJson(_asMap(response.data));
  }

  /// Waits for Media V1 processing and returns only a Ready asset.
  /// Failed processing and timeout conditions are surfaced as typed exceptions.
  Future<MediaAssetDetails> waitForMediaAssetReady({
    required String mediaAssetId,
    Duration timeout = const Duration(seconds: 30),
    Duration pollInterval = const Duration(seconds: 1),
  }) async {
    _validateId(mediaAssetId, 'mediaAssetId');
    if (timeout <= Duration.zero || pollInterval <= Duration.zero) {
      throw ArgumentError('Media wait timeout and poll interval must be positive.');
    }

    final stopwatch = Stopwatch()..start();
    while (true) {
      final details = await getMediaAssetDetails(mediaAssetId);
      if (details.hasFailed) {
        throw StateError(
          'Media processing failed (${details.failureCode ?? 'unknown'}): '
          '${details.failureMessage ?? 'No failure details were returned.'}',
        );
      }
      if (details.isReady) return details;

      final remaining = timeout - stopwatch.elapsed;
      if (remaining <= Duration.zero) {
        throw TimeoutException(
          'Media asset $mediaAssetId did not become Ready.',
          timeout,
        );
      }
      await Future<void>.delayed(
        remaining < pollInterval ? remaining : pollInterval,
      );
    }
  }

  Future<Cart> getCart() async {
    final response = await core.http.get(
      '$_commercePath/cart',
      authMode: MebablAuthMode.user,
    );
    return Cart.fromJson(_asMap(response.data));
  }

  /// Lists delivery addresses saved by the signed-in customer.
  Future<List<CustomerAddress>> getCustomerAddresses() async {
    final response = await core.http.get(
      '$_commercePath/addresses',
      authMode: MebablAuthMode.user,
    );
    return _asList(response.data)
        .map(CustomerAddress.fromJson)
        .where((address) => address.id.isNotEmpty)
        .toList(growable: false);
  }

  /// Saves a delivery address for the current customer and returns its ID.
  Future<String> createCustomerAddress({
    required String fullName,
    required String phone,
    required String line1,
    required String city,
    required String country,
    String? line2,
    String? region,
    String? postalCode,
    num? latitude,
    num? longitude,
    bool isDefault = false,
  }) async {
    final values = {
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      'line1': line1.trim(),
      'city': city.trim(),
      'country': country.trim(),
    };
    if (values.values.any((value) => value.isEmpty)) {
      throw ArgumentError('Name, phone, address line, city and country are required.');
    }
    if (values['fullName']!.length > 160 || values['phone']!.length > 32 ||
        values['line1']!.length > 240 || values['city']!.length > 100 ||
        values['country']!.length > 100 || (line2?.trim().length ?? 0) > 240 ||
        (region?.trim().length ?? 0) > 100 ||
        (postalCode?.trim().length ?? 0) > 24 ||
        (latitude != null && (latitude < -90 || latitude > 90)) ||
        (longitude != null && (longitude < -180 || longitude > 180))) {
      throw ArgumentError('One or more delivery address fields exceed backend limits.');
    }

    final response = await core.http.post(
      '$_commercePath/addresses',
      data: {
        ...values,
        if (line2 != null && line2.trim().isNotEmpty) 'line2': line2.trim(),
        if (region != null && region.trim().isNotEmpty) 'region': region.trim(),
        if (postalCode != null && postalCode.trim().isNotEmpty)
          'postalCode': postalCode.trim(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        'isDefault': isDefault,
      },
      authMode: MebablAuthMode.user,
    );
    final payload = _asMap(response.data);
    final id = (payload['id'] ?? payload['Id'])?.toString().trim();
    if (id == null || id.isEmpty) {
      throw const FormatException('The create-address response did not contain an address ID.');
    }
    return id;
  }

  /// Checks out the current cart through the merchant-aware marketplace flow.
  /// The backend creates one parent order and a separate fulfillment order per store.
  Future<String> checkout({
    required String addressId,
    String paymentMethod = 'CashOnDelivery',
    required String idempotencyKey,
    String? customerNotes,
    String? couponCode,
    Map<String, String>? shippingRateIdsByStore,
  }) async {
    _validateId(addressId, 'addressId');
    final normalizedPaymentMethod = paymentMethod.trim();
    if (!const {'CashOnDelivery', 'Online'}.contains(normalizedPaymentMethod)) {
      throw ArgumentError.value(paymentMethod, 'paymentMethod');
    }
    if (idempotencyKey.trim().isEmpty || idempotencyKey.trim().length > 100) {
      throw ArgumentError.value(idempotencyKey, 'idempotencyKey');
    }
    if ((customerNotes?.length ?? 0) > 1000) {
      throw ArgumentError.value(customerNotes, 'customerNotes');
    }
    final response = await core.http.post(
      '$_commercePath/checkout',
      data: {
        'addressId': addressId.trim(),
        'paymentMethod': normalizedPaymentMethod,
        'idempotencyKey': idempotencyKey.trim(),
        if (customerNotes != null && customerNotes.trim().isNotEmpty)
          'customerNotes': customerNotes.trim(),
        if (couponCode != null && couponCode.trim().isNotEmpty)
          'couponCode': couponCode.trim(),
        if (shippingRateIdsByStore != null && shippingRateIdsByStore.isNotEmpty)
          'shippingRateIdsByStore': shippingRateIdsByStore,
      },
      authMode: MebablAuthMode.user,
    );
    final payload = _asMap(response.data);
    final id = (payload['id'] ?? payload['orderId'] ?? payload['Id'])
        ?.toString()
        .trim();
    if (id == null || id.isEmpty) {
      throw const FormatException('The checkout response did not contain an order ID.');
    }
    return id;
  }

  Future<Cart> addToCart({
    required String productId,
    required int quantity,
    String? productVariantId,
  }) async {
    _validateId(productId, 'productId');
    if (quantity < 1) throw ArgumentError.value(quantity, 'quantity');
    // The API responds with the created cart-item ID, not a Cart document.
    await core.http.post(
      '$_commercePath/cart/items',
      data: {
        'productId': productId,
        'quantity': quantity,
        if (productVariantId != null && productVariantId.trim().isNotEmpty)
          'productVariantId': productVariantId.trim(),
      },
      authMode: MebablAuthMode.user,
    );
    return getCart();
  }

  Future<Cart> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    _validateId(itemId, 'itemId');
    if (quantity < 1) throw ArgumentError.value(quantity, 'quantity');
    // The SDK API contract uses PUT and returns NoContent on success.
    await core.http.put(
      '$_commercePath/cart/items/${Uri.encodeComponent(itemId)}',
      data: {'quantity': quantity},
      authMode: MebablAuthMode.user,
    );
    return getCart();
  }

  Future<Cart> removeCartItem(String itemId) async {
    _validateId(itemId, 'itemId');
    await core.http.delete(
      '$_commercePath/cart/items/${Uri.encodeComponent(itemId)}',
      authMode: MebablAuthMode.user,
    );
    return getCart();
  }

  Future<List<Order>> getOrders({int page = 1, int pageSize = 20}) async {
    _validatePage(page, pageSize);
    final response = await core.http.get(
      '$_commercePath/orders',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return _asList(response.data)
        .map(Order.fromJson)
        .toList(growable: false);
  }

  Future<Order> getOrder(String orderId) async {
    _validateId(orderId, 'orderId');
    final response = await core.http.get(
      '$_commercePath/orders/${Uri.encodeComponent(orderId)}',
      authMode: MebablAuthMode.user,
    );
    return Order.fromJson(_asMap(response.data));
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    throw const FormatException('The Commerce API returned an invalid object.');
  }

  static List<Map<String, dynamic>> _asList(Object? value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => item.map((key, val) => MapEntry(key.toString(), val)))
          .toList(growable: false);
    }
    throw const FormatException('The Commerce API returned an invalid list.');
  }

  static void _validateId(String value, String name) {
    if (value.trim().isEmpty) throw ArgumentError.value(value, name);
  }

  static void _validatePage(int page, int pageSize) {
    if (page < 1) throw ArgumentError.value(page, 'page');
    if (pageSize < 1 || pageSize > 100) {
      throw ArgumentError.value(pageSize, 'pageSize');
    }
  }
}
