import 'package:mebabl_commerce/models/commerce_advanced_models.dart';
import 'package:mebabl_commerce/models/commerce_order_models.dart';
import 'package:mebabl_commerce/models/merchant_catalog_models.dart';
import 'package:mebabl_commerce/models/merchant_store_access.dart';
import 'package:mebabl_commerce/src/commerce_api_routes.dart';
import 'package:mebabl_commerce/src/mebabl_commerce_service.dart';
import 'package:mebabl_core/mebabl_core.dart';

/// Merchant catalog, inventory and order-lifecycle SDK operations.
///
/// All methods use the signed-in Application User JWT. Backend handlers remain
/// authoritative for store membership, role permissions, pricing, stock and
/// order transitions. No UI layer needs to construct commerce HTTP requests.
extension MebablCommerceMerchantService on MebablCommerceService {
  String _merchantStorePath(String storeId) =>
      CommerceApiRoutes.merchantStore(storeId);

  String _merchantProductPath(String storeId, String productId) =>
      CommerceApiRoutes.merchantProduct(storeId, productId);

  // ---------------------------------------------------------------------------
  // Store profile and members
  // ---------------------------------------------------------------------------

  /// Returns the effective server-calculated role and permission flags for this store.
  /// The SDK never infers access locally from a role label.
  Future<MerchantStoreAccess> getMyStoreAccess(String storeId) async {
    _merchantRequireId(storeId, 'storeId');
    final response = await core.http.get(
      '${_merchantStorePath(storeId)}/my-access',
      authMode: MebablAuthMode.user,
    );
    return MerchantStoreAccess.fromJson(
      commerceJsonMap(response.data, label: 'Merchant store access'),
    );
  }

  Future<void> updateMerchantStoreProfile({
    required String storeId,
    required String name,
    String? description,
    String? contactEmail,
    String? contactPhone,
    num defaultShippingFee = 0,
    num? freeShippingThreshold,
    String? logoMediaAssetId,
    String? bannerMediaAssetId,
    bool removeLogo = false,
    bool removeBanner = false,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireText(name, 'name', 160);
    if (defaultShippingFee < 0 ||
        (freeShippingThreshold != null && freeShippingThreshold < 0) ||
        (description?.length ?? 0) > 4000 ||
        (contactEmail?.length ?? 0) > 320 ||
        (contactPhone?.length ?? 0) > 32) {
      throw ArgumentError('Store profile or shipping values are invalid.');
    }
    if ((removeLogo && (logoMediaAssetId?.trim().isNotEmpty ?? false)) ||
        (removeBanner && (bannerMediaAssetId?.trim().isNotEmpty ?? false))) {
      throw ArgumentError(
        'A store image cannot be replaced and removed in the same request.',
      );
    }
    if (logoMediaAssetId != null && logoMediaAssetId.trim().isEmpty) {
      throw ArgumentError.value(logoMediaAssetId, 'logoMediaAssetId');
    }
    if (bannerMediaAssetId != null && bannerMediaAssetId.trim().isEmpty) {
      throw ArgumentError.value(bannerMediaAssetId, 'bannerMediaAssetId');
    }
    await core.http.put(
      _merchantStorePath(storeId),
      data: {
        'Name': name.trim(),
        'Description': _merchantOptional(description),
        'ContactEmail': _merchantOptional(contactEmail),
        'ContactPhone': _merchantOptional(contactPhone),
        'DefaultShippingFee': defaultShippingFee,
        'FreeShippingThreshold': freeShippingThreshold,
        'LogoMediaAssetId': _merchantOptional(logoMediaAssetId),
        'BannerMediaAssetId': _merchantOptional(bannerMediaAssetId),
        'RemoveLogo': removeLogo,
        'RemoveBanner': removeBanner,
      },
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> setMerchantStoreStatus({
    required String storeId,
    required String status,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    final value = status.trim();
    if (!const {'Active', 'Paused'}.contains(value)) {
      throw ArgumentError.value(status, 'status', 'Expected Active or Paused.');
    }
    await core.http.patch(
      '${_merchantStorePath(storeId)}/status',
      data: {'Status': value},
      authMode: MebablAuthMode.user,
    );
  }

  Future<List<CommerceJson>> getMerchantStoreMembers(String storeId) async {
    _merchantRequireId(storeId, 'storeId');
    final response = await core.http.get(
      '${_merchantStorePath(storeId)}/members',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant store members');
  }

  Future<String> addMerchantStoreMember({
    required String storeId,
    String? accountId,
    @Deprecated('Pass accountId; this value identifies a Project Account.')
    String? userId,
    required String role,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    if (accountId != null &&
        userId != null &&
        accountId.trim() != userId.trim()) {
      throw ArgumentError(
        'Pass either accountId or the legacy userId alias, not different values.',
      );
    }
    final selectedAccountId = accountId ?? userId;
    _merchantRequireId(selectedAccountId ?? '', 'accountId');
    _merchantRequireText(role, 'role', 32);
    final response = await core.http.post(
      '${_merchantStorePath(storeId)}/members',
      // The current backend DTO still names this field UserId, but the
      // Project-scoped handler resolves the supplied value against Accounts.Id.
      data: {'UserId': selectedAccountId!.trim(), 'Role': role.trim()},
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'store member');
  }

  Future<void> removeMerchantStoreMember({
    required String storeId,
    required String memberId,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(memberId, 'memberId');
    await core.http.delete(
      '${_merchantStorePath(storeId)}/members/${Uri.encodeComponent(memberId)}',
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Merchant products and categories
  // ---------------------------------------------------------------------------

  Future<List<MerchantStoreProduct>> getMerchantProducts({
    required String storeId,
    int page = 1,
    int pageSize = 50,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantValidatePage(page, pageSize);
    final response = await core.http.get(
      '${_merchantStorePath(storeId)}/products',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant products')
        .map(
          (item) => MerchantStoreProduct.fromJson(
            item,
            resolveMediaUrl: (value) => core.http.resolveUrl(value).toString(),
          ),
        )
        .where((product) => product.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<String> createMerchantProduct({
    required String storeId,
    required String name,
    required num price,
    required String currency,
    required int stockQuantity,
    String? description,
    String? sku,
    String? slug,
    num? compareAtPrice,
    String? categoryId,
    bool trackInventory = true,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantValidateProduct(
      name,
      price,
      currency,
      stockQuantity,
      compareAtPrice,
    );
    if ((description?.length ?? 0) > 4000 ||
        (sku?.trim().length ?? 0) > 80 ||
        (slug?.trim().length ?? 0) > 190) {
      throw ArgumentError(
        'Product description, SKU or slug exceeds backend limits.',
      );
    }
    final response = await core.http.post(
      '${_merchantStorePath(storeId)}/products',
      data: {
        'Name': name.trim(),
        'Price': price,
        'Currency': currency.trim().toUpperCase(),
        'StockQuantity': stockQuantity,
        'Description': _merchantOptional(description),
        'Sku': _merchantOptional(sku),
        'Slug': _merchantOptional(slug),
        'CompareAtPrice': compareAtPrice,
        'CategoryId': _merchantOptional(categoryId),
        'TrackInventory': trackInventory,
      },
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'product');
  }

  /// Updates product catalog fields. Inventory is not changed by this route;
  /// use [adjustMerchantProductInventory] for stock ledger operations.
  Future<void> updateMerchantProduct({
    required String storeId,
    required String productId,
    required String name,
    required num price,
    required String currency,
    @Deprecated(
      'This legacy argument is ignored by the backend. Use adjustMerchantProductInventory.',
    )
    int stockQuantity = 0,
    required bool isActive,
    String? description,
    String? sku,
    String? slug,
    num? compareAtPrice,
    String? categoryId,
    bool trackInventory = true,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    // The backend retains StockQuantity on its legacy request DTO but ignores
    // it: physical stock can only change through the inventory ledger APIs.
    _merchantValidateProduct(name, price, currency, 0, compareAtPrice);
    if ((description?.length ?? 0) > 4000 ||
        (sku?.trim().length ?? 0) > 80 ||
        (slug?.trim().length ?? 0) > 190) {
      throw ArgumentError(
        'Product description, SKU or slug exceeds backend limits.',
      );
    }
    await core.http.put(
      _merchantProductPath(storeId, productId),
      data: {
        'Name': name.trim(),
        'Price': price,
        'Currency': currency.trim().toUpperCase(),
        'IsActive': isActive,
        'Description': _merchantOptional(description),
        'Sku': _merchantOptional(sku),
        'Slug': _merchantOptional(slug),
        'CompareAtPrice': compareAtPrice,
        'CategoryId': _merchantOptional(categoryId),
        'TrackInventory': trackInventory,
      },
      authMode: MebablAuthMode.user,
    );
  }

  /// Archives a product without deleting historical order data.
  Future<void> archiveMerchantProduct({
    required String storeId,
    required String productId,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    await core.http.delete(
      _merchantProductPath(storeId, productId),
      authMode: MebablAuthMode.user,
    );
  }

  Future<List<MerchantProductCategory>> getMerchantCategories(
    String storeId,
  ) async {
    _merchantRequireId(storeId, 'storeId');
    final response = await core.http.get(
      '${_merchantStorePath(storeId)}/categories',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant categories')
        .map(MerchantProductCategory.fromJson)
        .where((category) => category.id.isNotEmpty)
        .toList(growable: false);
  }

  Future<String> createMerchantCategory({
    required String storeId,
    required String name,
    required String slug,
    String? description,
    String? parentCategoryId,
    int sortOrder = 0,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireText(name, 'name', 180);
    _merchantRequireText(slug, 'slug', 190);
    if ((description?.length ?? 0) > 2000 || sortOrder < 0) {
      throw ArgumentError('Category description or sort order is invalid.');
    }
    final response = await core.http.post(
      '${_merchantStorePath(storeId)}/categories',
      data: {
        'Name': name.trim(),
        'Slug': slug.trim(),
        'Description': _merchantOptional(description),
        'ParentCategoryId': _merchantOptional(parentCategoryId),
        'SortOrder': sortOrder,
      },
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'product category');
  }

  Future<void> updateMerchantCategory({
    required String storeId,
    required String categoryId,
    required String name,
    required String slug,
    String? description,
    String? parentCategoryId,
    int sortOrder = 0,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(categoryId, 'categoryId');
    _merchantRequireText(name, 'name', 180);
    _merchantRequireText(slug, 'slug', 190);
    if ((description?.length ?? 0) > 2000 || sortOrder < 0) {
      throw ArgumentError('Category description or sort order is invalid.');
    }
    await core.http.put(
      '${_merchantStorePath(storeId)}/categories/${Uri.encodeComponent(categoryId)}',
      data: {
        'Name': name.trim(),
        'Slug': slug.trim(),
        'Description': _merchantOptional(description),
        'ParentCategoryId': _merchantOptional(parentCategoryId),
        'SortOrder': sortOrder,
      },
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Product options, variants, images and stock ledger
  // ---------------------------------------------------------------------------

  Future<ProductVariantCatalog> getMerchantProductVariants({
    required String storeId,
    required String productId,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    final response = await core.http.get(
      '${_merchantProductPath(storeId, productId)}/variants',
      authMode: MebablAuthMode.user,
    );
    return ProductVariantCatalog.fromJson(
      commerceJsonMap(response.data, label: 'Managed product variants'),
      resolveMediaUrl: (value) => core.http.resolveUrl(value).toString(),
    );
  }

  Future<String> createMerchantProductOption({
    required String storeId,
    required String productId,
    required String name,
    required List<MerchantProductOptionValueInput> values,
    int position = 0,
    bool isRequired = true,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    _merchantRequireText(name, 'name', 80);
    if (values.isEmpty || values.length > 100 || position < 0) {
      throw ArgumentError(
        'An option requires 1–100 values and a non-negative position.',
      );
    }
    final response = await core.http.post(
      '${_merchantProductPath(storeId, productId)}/options',
      data: {
        'Name': name.trim(),
        'Values': values.map((value) => value.toJson()).toList(growable: false),
        'Position': position,
        'IsRequired': isRequired,
      },
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'product option');
  }

  Future<void> updateMerchantProductOption({
    required String storeId,
    required String productId,
    required String optionId,
    required String name,
    required int position,
    bool isRequired = true,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    _merchantRequireId(optionId, 'optionId');
    _merchantRequireText(name, 'name', 80);
    if (position < 0) throw ArgumentError.value(position, 'position');
    await core.http.put(
      '${_merchantProductPath(storeId, productId)}/options/${Uri.encodeComponent(optionId)}',
      data: {
        'Name': name.trim(),
        'Position': position,
        'IsRequired': isRequired,
      },
      authMode: MebablAuthMode.user,
    );
  }

  Future<int> addMerchantProductOptionValues({
    required String storeId,
    required String productId,
    required String optionId,
    required List<MerchantProductOptionValueInput> values,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    _merchantRequireId(optionId, 'optionId');
    if (values.isEmpty || values.length > 100) {
      throw ArgumentError('Provide between 1 and 100 option values.');
    }
    final response = await core.http.post(
      '${_merchantProductPath(storeId, productId)}/options/${Uri.encodeComponent(optionId)}/values',
      data: {
        'Values': values.map((value) => value.toJson()).toList(growable: false),
      },
      authMode: MebablAuthMode.user,
    );
    final body = commerceJsonMap(response.data, label: 'Added option values');
    final count = body['added'] ?? body['Added'];
    if (count is num) return count.toInt();
    return int.tryParse(count?.toString() ?? '') ?? values.length;
  }

  Future<void> updateMerchantProductOptionValue({
    required String storeId,
    required String productId,
    required String optionId,
    required String valueId,
    required String value,
    required int position,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'optionId': optionId,
      'valueId': valueId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    _merchantRequireText(value, 'value', 100);
    if (position < 0) throw ArgumentError.value(position, 'position');
    await core.http.put(
      '${_merchantProductPath(storeId, productId)}/options/${Uri.encodeComponent(optionId)}/values/${Uri.encodeComponent(valueId)}',
      data: {'Value': value.trim(), 'Position': position},
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> removeMerchantProductOptionValue({
    required String storeId,
    required String productId,
    required String optionId,
    required String valueId,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'optionId': optionId,
      'valueId': valueId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    await core.http.delete(
      '${_merchantProductPath(storeId, productId)}/options/${Uri.encodeComponent(optionId)}/values/${Uri.encodeComponent(valueId)}',
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> removeMerchantProductOption({
    required String storeId,
    required String productId,
    required String optionId,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'optionId': optionId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    await core.http.delete(
      '${_merchantProductPath(storeId, productId)}/options/${Uri.encodeComponent(optionId)}',
      authMode: MebablAuthMode.user,
    );
  }

  Future<String> createMerchantProductVariant({
    required String storeId,
    required String productId,
    required String sku,
    required List<String> optionValueIds,
    String? displayName,
    String? barcode,
    num? price,
    num? compareAtPrice,
    int stockQuantity = 0,
    bool? trackInventory,
    int? weightGrams,
    bool transferParentStockToFirstVariant = false,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    _merchantRequireText(sku, 'sku', 80);
    if (optionValueIds.isEmpty ||
        optionValueIds.length > 20 ||
        stockQuantity < 0 ||
        (weightGrams != null && weightGrams < 0) ||
        (price != null && price < 0) ||
        (compareAtPrice != null && compareAtPrice < 0)) {
      throw ArgumentError('Product variant values are invalid.');
    }
    final response = await core.http.post(
      '${_merchantProductPath(storeId, productId)}/variants',
      data: {
        'Sku': sku.trim(),
        'OptionValueIds': optionValueIds,
        'DisplayName': _merchantOptional(displayName),
        'Barcode': _merchantOptional(barcode),
        'Price': price,
        'CompareAtPrice': compareAtPrice,
        'StockQuantity': stockQuantity,
        'TrackInventory': trackInventory,
        'WeightGrams': weightGrams,
        'TransferParentStockToFirstVariant': transferParentStockToFirstVariant,
      },
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'product variant');
  }

  Future<void> updateMerchantProductVariant({
    required String storeId,
    required String productId,
    required String variantId,
    required String displayName,
    required String sku,
    String? barcode,
    num? price,
    num? compareAtPrice,
    int? weightGrams,
    required bool isActive,
    bool? trackInventory,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'variantId': variantId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    _merchantRequireText(displayName, 'displayName', 200);
    _merchantRequireText(sku, 'sku', 80);
    if ((barcode?.length ?? 0) > 64 ||
        (weightGrams != null && weightGrams < 0) ||
        (price != null && price < 0) ||
        (compareAtPrice != null && compareAtPrice < 0)) {
      throw ArgumentError('Product variant values are invalid.');
    }
    await core.http.put(
      '${_merchantProductPath(storeId, productId)}/variants/${Uri.encodeComponent(variantId)}',
      data: {
        'DisplayName': displayName.trim(),
        'Sku': sku.trim(),
        'Barcode': _merchantOptional(barcode),
        'Price': price,
        'CompareAtPrice': compareAtPrice,
        'WeightGrams': weightGrams,
        'IsActive': isActive,
        'TrackInventory': trackInventory,
      },
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> archiveMerchantProductVariant({
    required String storeId,
    required String productId,
    required String variantId,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'variantId': variantId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    await core.http.delete(
      '${_merchantProductPath(storeId, productId)}/variants/${Uri.encodeComponent(variantId)}',
      authMode: MebablAuthMode.user,
    );
  }

  Future<int> adjustMerchantProductInventory({
    required String storeId,
    required String productId,
    required int quantityChange,
    required String reason,
    required String idempotencyKey,
    String? notes,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    _merchantRequireText(idempotencyKey, 'idempotencyKey', 160);
    if (quantityChange == 0 || quantityChange.abs() > 100000) {
      throw ArgumentError.value(quantityChange, 'quantityChange');
    }
    _merchantRequireText(reason, 'reason', 40);
    if ((notes?.length ?? 0) > 500) throw ArgumentError.value(notes, 'notes');
    final response = await core.http.post(
      '${_merchantProductPath(storeId, productId)}/inventory-adjustments',
      data: {
        'QuantityChange': quantityChange,
        'Reason': reason.trim(),
        'Notes': _merchantOptional(notes),
        'IdempotencyKey': idempotencyKey.trim(),
      },
      authMode: MebablAuthMode.user,
    );
    final body = commerceJsonMap(
      response.data,
      label: 'Product inventory adjustment',
    );
    final quantity = body['stockQuantity'] ?? body['StockQuantity'];
    if (quantity is num) return quantity.toInt();
    return int.tryParse(quantity?.toString() ?? '') ?? 0;
  }

  Future<int> adjustMerchantVariantInventory({
    required String storeId,
    required String productId,
    required String variantId,
    required int quantityChange,
    required String reason,
    required String idempotencyKey,
    String? notes,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'variantId': variantId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    _merchantRequireText(idempotencyKey, 'idempotencyKey', 160);
    if (quantityChange == 0 || quantityChange.abs() > 1000000) {
      throw ArgumentError.value(quantityChange, 'quantityChange');
    }
    _merchantRequireText(reason, 'reason', 40);
    if ((notes?.length ?? 0) > 1000) throw ArgumentError.value(notes, 'notes');
    final response = await core.http.post(
      '${_merchantProductPath(storeId, productId)}/variants/${Uri.encodeComponent(variantId)}/inventory-adjustments',
      data: {
        'QuantityChange': quantityChange,
        'Reason': reason.trim(),
        'Notes': _merchantOptional(notes),
        'IdempotencyKey': idempotencyKey.trim(),
      },
      authMode: MebablAuthMode.user,
    );
    final body = commerceJsonMap(
      response.data,
      label: 'Variant inventory adjustment',
    );
    final quantity = body['stockQuantity'] ?? body['StockQuantity'];
    if (quantity is num) return quantity.toInt();
    return int.tryParse(quantity?.toString() ?? '') ?? 0;
  }

  Future<int> setMerchantVariantInventoryTracking({
    required String storeId,
    required String productId,
    required String variantId,
    required bool trackInventory,
    int? initialStockQuantity,
    String? notes,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'variantId': variantId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    if (initialStockQuantity != null && initialStockQuantity < 0) {
      throw ArgumentError.value(initialStockQuantity, 'initialStockQuantity');
    }
    final response = await core.http.put(
      '${_merchantProductPath(storeId, productId)}/variants/${Uri.encodeComponent(variantId)}/inventory-tracking',
      data: {
        'TrackInventory': trackInventory,
        'InitialStockQuantity': initialStockQuantity,
        'Notes': _merchantOptional(notes),
      },
      authMode: MebablAuthMode.user,
    );
    final body = commerceJsonMap(
      response.data,
      label: 'Variant inventory tracking',
    );
    final quantity = body['stockQuantity'] ?? body['StockQuantity'];
    if (quantity is num) return quantity.toInt();
    return int.tryParse(quantity?.toString() ?? '') ?? 0;
  }

  Future<List<MerchantInventoryMovement>> getMerchantInventoryMovements({
    required String storeId,
    required String productId,
    int page = 1,
    int pageSize = 50,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    _merchantValidatePage(page, pageSize);
    final response = await core.http.get(
      '${_merchantProductPath(storeId, productId)}/inventory-movements',
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(
      response.data,
      label: 'Inventory movements',
    ).map(MerchantInventoryMovement.fromJson).toList(growable: false);
  }

  /// Lists the store-managed gallery and its Media V1 asset identifiers.
  Future<List<CommerceProductImage>> getMerchantProductImages({
    required String storeId,
    required String productId,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    final response = await core.http.get(
      CommerceApiRoutes.merchantProductImages(storeId, productId),
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant product images')
        .map(
          (item) => CommerceProductImage.fromJson(
            item,
            resolveUrl: (value) => core.http.resolveUrl(value).toString(),
          ),
        )
        .toList(growable: false);
  }

  /// Attaches a ready MediaAsset uploaded through mebabl_storage.
  /// The API accepts Project MediaAssetId references only.
  Future<String> attachMerchantProductImage({
    required String storeId,
    required String productId,
    required String mediaAssetId,
    int sortOrder = 0,
    String? productVariantId,
    String? altText,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    _merchantRequireId(mediaAssetId, 'mediaAssetId');
    if (sortOrder < 0) throw ArgumentError.value(sortOrder, 'sortOrder');
    if ((altText?.length ?? 0) > 500)
      throw ArgumentError('altText cannot exceed 500 characters.');
    final response = await core.http.post(
      CommerceApiRoutes.merchantProductImages(storeId, productId),
      data: {
        'MediaAssetId': mediaAssetId.trim(),
        'SortOrder': sortOrder,
        'ProductVariantId': _merchantOptional(productVariantId),
        'AltText': _merchantOptional(altText),
      },
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'product image link');
  }

  Future<void> updateMerchantProductImage({
    required String storeId,
    required String productId,
    required String imageId,
    required int sortOrder,
    String? altText,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'imageId': imageId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    if (sortOrder < 0 || (altText?.length ?? 0) > 500) {
      throw ArgumentError('Image sort order or alt text is invalid.');
    }
    await core.http.put(
      CommerceApiRoutes.merchantProductImage(storeId, productId, imageId),
      data: {'AltText': _merchantOptional(altText), 'SortOrder': sortOrder},
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> removeMerchantProductImage({
    required String storeId,
    required String productId,
    required String imageId,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'imageId': imageId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    await core.http.delete(
      CommerceApiRoutes.merchantProductImage(storeId, productId, imageId),
      authMode: MebablAuthMode.user,
    );
  }

  // Product-video upload is intentionally delegated to the Media V1 SDK.
  // Once Media returns a Ready private mediaAssetId, attach it using this API.
  Future<List<MerchantProductVideo>> getMerchantProductVideos({
    required String storeId,
    required String productId,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(productId, 'productId');
    final response = await core.http.get(
      CommerceApiRoutes.merchantProductVideos(storeId, productId),
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(
      response.data,
      label: 'Merchant product videos',
    ).map(MerchantProductVideo.fromJson).toList(growable: false);
  }

  Future<String> attachMerchantProductVideo({
    required String storeId,
    required String productId,
    required String mediaAssetId,
    String? caption,
    int? sortOrder,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'mediaAssetId': mediaAssetId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    if ((caption?.length ?? 0) > 500 || (sortOrder != null && sortOrder < 0)) {
      throw ArgumentError('Product video caption or order is invalid.');
    }
    final response = await core.http.post(
      CommerceApiRoutes.merchantProductVideos(storeId, productId),
      data: {
        'MediaAssetId': mediaAssetId.trim(),
        'Caption': _merchantOptional(caption),
        'SortOrder': sortOrder,
      },
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'product video link');
  }

  Future<void> updateMerchantProductVideo({
    required String storeId,
    required String productId,
    required String productVideoId,
    String? caption,
    required int sortOrder,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'productVideoId': productVideoId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    if ((caption?.length ?? 0) > 500 || sortOrder < 0) {
      throw ArgumentError('Product video caption or order is invalid.');
    }
    await core.http.put(
      '${_merchantProductPath(storeId, productId)}/videos/${Uri.encodeComponent(productVideoId)}',
      data: {'Caption': _merchantOptional(caption), 'SortOrder': sortOrder},
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> removeMerchantProductVideo({
    required String storeId,
    required String productId,
    required String productVideoId,
  }) async {
    for (final entry in {
      'storeId': storeId,
      'productId': productId,
      'productVideoId': productVideoId,
    }.entries) {
      _merchantRequireId(entry.value, entry.key);
    }
    await core.http.delete(
      '${_merchantProductPath(storeId, productId)}/videos/${Uri.encodeComponent(productVideoId)}',
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Customer and merchant order lifecycle
  // ---------------------------------------------------------------------------

  Future<List<CustomerCommerceOrder>> getMyCommerceOrders({
    int page = 1,
    int pageSize = 30,
  }) async {
    _merchantValidatePage(page, pageSize);
    final response = await core.http.get(
      CommerceApiRoutes.myCommerceOrders,
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(
      response.data,
      label: 'Customer commerce orders',
    ).map(CustomerCommerceOrder.fromJson).toList(growable: false);
  }

  Future<CommerceOrderTracking> getCustomerOrderTracking(String orderId) async {
    _merchantRequireId(orderId, 'orderId');
    final response = await core.http.get(
      CommerceApiRoutes.customerOrderTracking(orderId),
      authMode: MebablAuthMode.user,
    );
    return CommerceOrderTracking.fromJson(
      commerceJsonMap(response.data, label: 'Customer order tracking'),
    );
  }

  Future<void> cancelCustomerOrder({
    required String orderId,
    required String reason,
  }) async {
    _merchantRequireId(orderId, 'orderId');
    _merchantRequireText(reason, 'reason', 500);
    await core.http.post(
      CommerceApiRoutes.customerOrderCancellation(orderId),
      data: {'Reason': reason.trim()},
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> confirmCustomerOrderDelivery(String orderId) async {
    _merchantRequireId(orderId, 'orderId');
    await core.http.post(
      CommerceApiRoutes.customerOrderConfirmation(orderId),
      authMode: MebablAuthMode.user,
    );
  }

  Future<List<MerchantOrderSummary>> getMerchantOrders({
    int page = 1,
    int pageSize = 30,
    String? storeId,
  }) async {
    _merchantValidatePage(page, pageSize);
    if (storeId != null) _merchantRequireId(storeId, 'storeId');
    final response = await core.http.get(
      CommerceApiRoutes.merchantOrders,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        'storeId': ?storeId,
      },
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(
      response.data,
      label: 'Merchant orders',
    ).map(MerchantOrderSummary.fromJson).toList(growable: false);
  }

  Future<MerchantOrderDetails> getMerchantOrder(String merchantOrderId) async {
    _merchantRequireId(merchantOrderId, 'merchantOrderId');
    final response = await core.http.get(
      CommerceApiRoutes.merchantOrder(merchantOrderId),
      authMode: MebablAuthMode.user,
    );
    return MerchantOrderDetails.fromJson(
      commerceJsonMap(response.data, label: 'Merchant order'),
    );
  }

  Future<void> updateMerchantOrderStatus({
    required String merchantOrderId,
    required String status,
    String? notes,
  }) async {
    _merchantRequireId(merchantOrderId, 'merchantOrderId');
    _merchantRequireText(status, 'status', 40);
    if ((notes?.length ?? 0) > 1000) throw ArgumentError.value(notes, 'notes');
    await core.http.put(
      '${CommerceApiRoutes.merchantOrder(merchantOrderId)}/status',
      data: {'Status': status.trim(), 'Notes': _merchantOptional(notes)},
      authMode: MebablAuthMode.user,
    );
  }

  Future<String> createMerchantOrderShipment({
    required String merchantOrderId,
    required String carrier,
    String? trackingNumber,
    String? trackingUrl,
    String? assignedCourierAccountId,
    @Deprecated('Use assignedCourierAccountId for Project Account identity.')
    String? assignedCourierUserId,
    DateTime? estimatedDeliveryAt,
  }) async {
    _merchantRequireId(merchantOrderId, 'merchantOrderId');
    if (assignedCourierAccountId != null && assignedCourierUserId != null) {
      throw ArgumentError(
        'Pass assignedCourierAccountId or the deprecated assignedCourierUserId, not both.',
      );
    }
    _merchantRequireText(carrier, 'carrier', 100);
    if ((trackingNumber?.length ?? 0) > 120 ||
        (trackingUrl?.length ?? 0) > 1000) {
      throw ArgumentError('Shipment tracking fields exceed backend limits.');
    }
    final response = await core.http.post(
      CommerceApiRoutes.merchantOrderShipments(merchantOrderId),
      data: {
        'Carrier': carrier.trim(),
        'TrackingNumber': _merchantOptional(trackingNumber),
        'TrackingUrl': _merchantOptional(trackingUrl),
        'AssignedCourierAccountId': _merchantOptional(assignedCourierAccountId),
        // Legacy projection assignment remains accepted by the current API.
        'AssignedCourierUserId': _merchantOptional(assignedCourierUserId),
        'EstimatedDeliveryAt': estimatedDeliveryAt?.toUtc().toIso8601String(),
      },
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'shipment');
  }

  Future<List<AssignedDeliveryTask>> getMyAssignedShipments({
    int page = 1,
    int pageSize = 30,
  }) async {
    _merchantValidatePage(page, pageSize);
    final response = await core.http.get(
      CommerceApiRoutes.assignedShipments,
      queryParameters: {'page': page, 'pageSize': pageSize},
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(
      response.data,
      label: 'Assigned shipments',
    ).map(AssignedDeliveryTask.fromJson).toList(growable: false);
  }

  Future<void> updateCommerceShipmentStatus({
    required String shipmentId,
    required String status,
    String? notes,
  }) async {
    _merchantRequireId(shipmentId, 'shipmentId');
    _merchantRequireText(status, 'status', 40);
    if ((notes?.length ?? 0) > 1000) throw ArgumentError.value(notes, 'notes');
    await core.http.put(
      '${CommerceApiRoutes.shipment(shipmentId)}/status',
      data: {'Status': status.trim(), 'Notes': _merchantOptional(notes)},
      authMode: MebablAuthMode.user,
    );
  }

  Future<String> recordCommerceDeliveryProof({
    required String shipmentId,
    required String recipientName,
    String proofType = 'Photo',
    String? evidenceMediaAssetId,
    String? signatureMediaAssetId,
    String? notes,
    num cashCollectedAmount = 0,
  }) async {
    _merchantRequireId(shipmentId, 'shipmentId');
    _merchantRequireText(recipientName, 'recipientName', 160);
    if (!const {
      'Photo',
      'Signature',
      'PhotoAndSignature',
    }.contains(proofType)) {
      throw ArgumentError.value(proofType, 'proofType');
    }
    if ((proofType == 'Photo' &&
            (evidenceMediaAssetId == null ||
                evidenceMediaAssetId.trim().isEmpty)) ||
        (proofType == 'Signature' &&
            (signatureMediaAssetId == null ||
                signatureMediaAssetId.trim().isEmpty)) ||
        (proofType == 'PhotoAndSignature' &&
            ((evidenceMediaAssetId == null ||
                    evidenceMediaAssetId.trim().isEmpty) ||
                (signatureMediaAssetId == null ||
                    signatureMediaAssetId.trim().isEmpty)))) {
      throw ArgumentError(
        'Evidence files must match the selected delivery proof type.',
      );
    }
    if ((notes?.length ?? 0) > 1000 || cashCollectedAmount < 0) {
      throw ArgumentError(
        'Delivery proof notes or cash collection amount are invalid.',
      );
    }
    final response = await core.http.post(
      CommerceApiRoutes.shipmentDeliveryProof(shipmentId),
      data: {
        'RecipientName': recipientName.trim(),
        'ProofType': proofType,
        'EvidenceMediaAssetId': _merchantOptional(evidenceMediaAssetId),
        'SignatureMediaAssetId': _merchantOptional(signatureMediaAssetId),
        'Notes': _merchantOptional(notes),
        'CashCollectedAmount': cashCollectedAmount,
      },
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'delivery proof');
  }

  Future<void> collectCashOnDelivery({
    required String orderId,
    String? receiptReference,
  }) async {
    _merchantRequireId(orderId, 'orderId');
    if ((receiptReference?.length ?? 0) > 180) {
      throw ArgumentError.value(receiptReference, 'receiptReference');
    }
    await core.http.post(
      '${CommerceApiRoutes.customerOrder(orderId)}/cash-on-delivery/collect',
      data: {'ReceiptReference': _merchantOptional(receiptReference)},
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Merchant promotion management
  // ---------------------------------------------------------------------------

  Future<List<CommerceJson>> getMerchantPromotions(String storeId) async {
    _merchantRequireId(storeId, 'storeId');
    final response = await core.http.get(
      '${_merchantStorePath(storeId)}/promotions',
      authMode: MebablAuthMode.user,
    );
    return commerceJsonList(response.data, label: 'Merchant promotions');
  }

  Future<String> createMerchantPromotion({
    required String storeId,
    required String name,
    required String triggerType,
    required String discountType,
    required num discountValue,
    String? code,
    String? description,
    num minimumOrderAmount = 0,
    num? maximumDiscountAmount,
    DateTime? startsAtUtc,
    DateTime? endsAtUtc,
    int? usageLimit,
    int? perCustomerUsageLimit,
    int priority = 0,
    bool appliesToAllProducts = true,
    List<String> productIds = const [],
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireText(name, 'name', 160);
    _merchantRequireText(triggerType, 'triggerType', 24);
    _merchantRequireText(discountType, 'discountType', 24);
    if (discountValue <= 0 ||
        minimumOrderAmount < 0 ||
        (maximumDiscountAmount != null && maximumDiscountAmount < 0) ||
        (startsAtUtc != null &&
            endsAtUtc != null &&
            !endsAtUtc.isAfter(startsAtUtc))) {
      throw ArgumentError('Promotion values or date range are invalid.');
    }
    final response = await core.http.post(
      '${_merchantStorePath(storeId)}/promotions',
      data: _merchantPromotionBody(
        name: name,
        triggerType: triggerType,
        discountType: discountType,
        discountValue: discountValue,
        code: code,
        description: description,
        minimumOrderAmount: minimumOrderAmount,
        maximumDiscountAmount: maximumDiscountAmount,
        startsAtUtc: startsAtUtc,
        endsAtUtc: endsAtUtc,
        usageLimit: usageLimit,
        perCustomerUsageLimit: perCustomerUsageLimit,
        priority: priority,
        appliesToAllProducts: appliesToAllProducts,
        productIds: productIds,
      ),
      authMode: MebablAuthMode.user,
    );
    return _merchantCreatedId(response.data, 'promotion');
  }

  Future<void> updateMerchantPromotion({
    required String storeId,
    required String promotionId,
    required String name,
    required String triggerType,
    required String discountType,
    required num discountValue,
    String? code,
    String? description,
    num minimumOrderAmount = 0,
    num? maximumDiscountAmount,
    DateTime? startsAtUtc,
    DateTime? endsAtUtc,
    int? usageLimit,
    int? perCustomerUsageLimit,
    int priority = 0,
    bool appliesToAllProducts = true,
    List<String> productIds = const [],
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(promotionId, 'promotionId');
    _merchantRequireText(name, 'name', 160);
    if (discountValue <= 0 ||
        minimumOrderAmount < 0 ||
        (maximumDiscountAmount != null && maximumDiscountAmount < 0) ||
        (startsAtUtc != null &&
            endsAtUtc != null &&
            !endsAtUtc.isAfter(startsAtUtc))) {
      throw ArgumentError('Promotion values or date range are invalid.');
    }
    await core.http.put(
      '${_merchantStorePath(storeId)}/promotions/${Uri.encodeComponent(promotionId)}',
      data: _merchantPromotionBody(
        name: name,
        triggerType: triggerType,
        discountType: discountType,
        discountValue: discountValue,
        code: code,
        description: description,
        minimumOrderAmount: minimumOrderAmount,
        maximumDiscountAmount: maximumDiscountAmount,
        startsAtUtc: startsAtUtc,
        endsAtUtc: endsAtUtc,
        usageLimit: usageLimit,
        perCustomerUsageLimit: perCustomerUsageLimit,
        priority: priority,
        appliesToAllProducts: appliesToAllProducts,
        productIds: productIds,
      ),
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> setMerchantPromotionStatus({
    required String storeId,
    required String promotionId,
    required bool isActive,
  }) async {
    _merchantRequireId(storeId, 'storeId');
    _merchantRequireId(promotionId, 'promotionId');
    await core.http.patch(
      '${CommerceApiRoutes.storePromotion(storeId, promotionId)}/status',
      data: {'IsActive': isActive},
      authMode: MebablAuthMode.user,
    );
  }

  // ---------------------------------------------------------------------------
  // Customer address update/delete
  // ---------------------------------------------------------------------------

  Future<void> updateCustomerAddress({
    required String addressId,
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
    _merchantRequireId(addressId, 'addressId');
    for (final value in [fullName, phone, line1, city, country]) {
      if (value.trim().isEmpty)
        throw ArgumentError('Required address fields cannot be empty.');
    }
    await core.http.put(
      CommerceApiRoutes.customerAddress(addressId),
      data: {
        'FullName': fullName.trim(),
        'Phone': phone.trim(),
        'Line1': line1.trim(),
        'City': city.trim(),
        'Country': country.trim(),
        'Line2': _merchantOptional(line2),
        'Region': _merchantOptional(region),
        'PostalCode': _merchantOptional(postalCode),
        'Latitude': latitude,
        'Longitude': longitude,
        'IsDefault': isDefault,
      },
      authMode: MebablAuthMode.user,
    );
  }

  Future<void> deleteCustomerAddress(String addressId) async {
    _merchantRequireId(addressId, 'addressId');
    await core.http.delete(
      CommerceApiRoutes.customerAddress(addressId),
      authMode: MebablAuthMode.user,
    );
  }
}

CommerceJson _merchantPromotionBody({
  required String name,
  required String triggerType,
  required String discountType,
  required num discountValue,
  String? code,
  String? description,
  required num minimumOrderAmount,
  num? maximumDiscountAmount,
  DateTime? startsAtUtc,
  DateTime? endsAtUtc,
  int? usageLimit,
  int? perCustomerUsageLimit,
  required int priority,
  required bool appliesToAllProducts,
  required List<String> productIds,
}) => {
  'Name': name.trim(),
  'TriggerType': triggerType.trim(),
  'DiscountType': discountType.trim(),
  'DiscountValue': discountValue,
  'Code': _merchantOptional(code),
  'Description': _merchantOptional(description),
  'MinimumOrderAmount': minimumOrderAmount,
  'MaximumDiscountAmount': maximumDiscountAmount,
  'StartsAtUtc': startsAtUtc?.toUtc().toIso8601String(),
  'EndsAtUtc': endsAtUtc?.toUtc().toIso8601String(),
  'UsageLimit': usageLimit,
  'PerCustomerUsageLimit': perCustomerUsageLimit,
  'Priority': priority,
  'AppliesToAllProducts': appliesToAllProducts,
  'ProductIds': productIds,
};

Object? _merchantOptional(String? value) {
  final normalized = value?.trim();
  return normalized == null || normalized.isEmpty ? null : normalized;
}

String _merchantCreatedId(Object? response, String label) {
  final map = commerceJsonMap(response, label: '$label creation');
  final value = map['id'] ?? map['Id'] ?? map['productId'] ?? map['ProductId'];
  final id = value?.toString().trim();
  if (id == null || id.isEmpty) {
    throw FormatException(
      'The $label creation response did not include an ID.',
    );
  }
  return id;
}

void _merchantRequireId(String value, String name) {
  if (value.trim().isEmpty) throw ArgumentError.value(value, name);
}

void _merchantRequireText(String value, String name, int maximumLength) {
  if (value.trim().isEmpty || value.trim().length > maximumLength) {
    throw ArgumentError.value(value, name);
  }
}

void _merchantValidatePage(int page, int pageSize) {
  if (page < 1) throw ArgumentError.value(page, 'page');
  if (pageSize < 1 || pageSize > 100)
    throw ArgumentError.value(pageSize, 'pageSize');
}

void _merchantValidateProduct(
  String name,
  num price,
  String currency,
  int stockQuantity,
  num? compareAtPrice,
) {
  _merchantRequireText(name, 'name', 200);
  if (price < 0 ||
      price > 9999999999999999.99 ||
      stockQuantity < 0 ||
      (compareAtPrice != null &&
          (compareAtPrice < 0 || compareAtPrice > 9999999999999999.99)) ||
      !RegExp(r'^[A-Za-z]{3}$').hasMatch(currency.trim())) {
    throw ArgumentError('Product price, stock or currency is invalid.');
  }
}
