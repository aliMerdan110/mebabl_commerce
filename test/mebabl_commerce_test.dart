import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_commerce/mebabl_commerce.dart';

void main() {
  group('Merchant membership model', () {
    test('parses backend role and approval status without inferring access', () {
      final store = MerchantStoreMembership.fromJson({
        'id': 'store-1',
        'name': 'Babilo Store',
        'slug': 'babilo-store',
        'currency': 'IQD',
        'status': 'PendingApproval',
        'role': 'Owner',
        'defaultShippingFee': 1500,
        'freeShippingThreshold': 50000,
        'createdAt': '2026-12-02T10:00:00Z',
      });

      expect(store.id, 'store-1');
      expect(store.role, 'Owner');
      expect(store.isOwner, isTrue);
      expect(store.isPendingApproval, isTrue);
      expect(store.isActive, isFalse);
      expect(store.defaultShippingFee, 1500);
      expect(store.freeShippingThreshold, 50000);
    });

    test('parses PascalCase membership DTOs as well', () {
      final store = MerchantStoreMembership.fromJson({
        'Id': 'store-2',
        'Name': 'Second Store',
        'Slug': 'second-store',
        'Currency': 'USD',
        'Status': 'Active',
        'Role': 'Inventory',
        'DefaultShippingFee': 0,
      });

      expect(store.role, 'Inventory');
      expect(store.isActive, isTrue);
    });
  });

  group('Storefront models', () {
    test('Product parses the current storefront DTO', () {
      final product = Product.fromJson({
        'id': 'product-1',
        'storeId': 'store-1',
        'storeName': 'Babilo Store',
        'storeSlug': 'babilo-store',
        'categoryId': 'category-1',
        'name': 'Phone',
        'description': 'Description',
        'sku': 'PH-001',
        'slug': 'phone',
        'price': 1250.5,
        'compareAtPrice': 1500,
        'currency': 'IQD',
        'stockQuantity': 10,
        'trackInventory': true,
        'weightGrams': 180,
        'primaryMediaAssetId': 'media-1',
        'images': [
          {
            'id': 'link-1',
            'productId': 'product-1',
            'mediaAssetId': 'media-1',
            'sortOrder': 0,
            'thumbnailUrl': '/images/media-1?variant=Thumbnail',
            'contentUrl': '/images/media-1?variant=ImageMedium',
            'largeUrl': '/images/media-1?variant=ImageLarge',
            'width': 1200,
            'height': 1200,
          },
          {
            'id': 'link-2',
            'productId': 'product-1',
            'mediaAssetId': 'media-2',
            'sortOrder': 1,
          },
        ],
        'hasVariants': true,
        'variantCount': 3,
        'priceRangeMax': 1600,
      });

      expect(product.id, 'product-1');
      expect(product.storeName, 'Babilo Store');
      expect(product.price, 1250.5);
      expect(product.hasVariants, isTrue);
      expect(product.images.map((image) => image.mediaAssetId), ['media-1', 'media-2']);
      expect(product.primaryImage?.mediaAssetId, 'media-1');
      expect(product.images.first.width, 1200);
      expect(product.createdAt.millisecondsSinceEpoch, 0);
    });

    test('ProductPage parses paginated product response', () {
      final page = ProductPage.fromJson({
        'page': 2,
        'pageSize': 24,
        'totalCount': 30,
        'items': [
          {'id': 'p-1', 'name': 'Product', 'price': 900, 'currency': 'IQD'},
        ],
      });

      expect(page.page, 2);
      expect(page.totalCount, 30);
      expect(page.items.single.id, 'p-1');
    });

    test('StorefrontStore and ProductCategory parse API records', () {
      final store = StorefrontStore.fromJson({
        'id': 'store-1',
        'name': 'Store',
        'slug': 'store',
        'currency': 'IQD',
        'defaultShippingFee': 500,
        'freeShippingThreshold': 10000,
      });
      final category = ProductCategory.fromJson({
        'id': 'category-1',
        'name': 'Electronics',
        'slug': 'electronics',
        'sortOrder': 2,
        'isActive': true,
      });

      expect(store.defaultShippingFee, 500);
      expect(category.name, 'Electronics');
    });
  });


  group('Commerce Media V1 models', () {
    test('parses product image links and renditions', () {
      final image = ProductImage.fromJson({
        'Id': 'image-link-1',
        'ProductId': 'product-1',
        'MediaAssetId': 'media-1',
        'SortOrder': 3,
        'ProductVariantId': 'variant-1',
        'AltText': 'Blue phone',
        'Width': 1280,
        'Height': 1280,
        'ThumbnailUrl': '/image?variant=Thumbnail',
        'ContentUrl': '/image?variant=ImageMedium',
        'LargeUrl': '/image?variant=ImageLarge',
      });

      expect(image.mediaAssetId, 'media-1');
      expect(image.productVariantId, 'variant-1');
      expect(image.sortOrder, 3);
      expect(image.contentUrl, '/image?variant=ImageMedium');
    });

    test('parses uploaded image response and Media V1 readiness', () {
      final upload = ProductImageUploadResult.fromJson({
        'mediaAssetId': 'media-1',
        'status': 'Processing',
        'visibility': 'Private',
        'maximumSizeBytes': 20971520,
        'mediaDetailsUrl': '/api/sdk/media/media-1',
        'nextStep': 'Wait for Ready',
      });
      expect(upload.isReady, isFalse);
      expect(upload.maximumSizeBytes, 20971520);

      final media = MediaAssetDetails.fromJson({
        'id': 'media-1',
        'kind': 'Image',
        'visibility': 'Private',
        'status': 'Ready',
        'originalFileName': 'phone.webp',
        'originalContentType': 'image/webp',
        'originalSizeBytes': 1024,
        'createdAt': '2026-12-07T10:00:00Z',
        'originalContentUrl': '/api/sdk/media/media-1/content',
        'variants': [
          {
            'kind': 'ImageMedium',
            'contentType': 'image/jpeg',
            'extension': 'jpg',
            'sizeBytes': 800,
            'width': 800,
            'height': 800,
            'contentUrl': '/api/sdk/media/media-1/variants/ImageMedium/content',
          },
        ],
      });
      expect(media.isReady, isTrue);
      expect(media.variants.single.kind, 'ImageMedium');
    });
  });

  group('Commerce payment and return contracts', () {
    test('parses payment provider discovery records', () {
      final provider = CommercePaymentProvider.fromJson({
        'providerCode': 'ExamplePay',
        'displayName': 'Example Pay',
        'isSandbox': true,
      });
      expect(provider.providerCode, 'ExamplePay');
      expect(provider.isSandbox, isTrue);
    });

    test('serializes the exact return inventory disposition contract', () {
      const receipt = CommerceReturnReceiptItemInput(
        returnItemId: 'return-item-1',
        receivedQuantity: 2,
        receivedCondition: 'Opened box',
        inventoryDisposition: ReturnInventoryDisposition.quarantine,
      );
      expect(receipt.toJson(), {
        'returnItemId': 'return-item-1',
        'receivedQuantity': 2,
        'receivedCondition': 'Opened box',
        'inventoryDisposition': 'Quarantine',
      });
      expect(ReturnInventoryResolution.restock.wireValue, 'Restock');
      expect(ReturnInventoryResolution.discard.wireValue, 'Discard');
    });
  });

  group('Customer address model', () {
    test('parses customer address DTO including default status', () {
      final address = CustomerAddress.fromJson({
        'id': 'address-1',
        'fullName': 'Customer',
        'phone': '+9647000000000',
        'line1': 'Main street',
        'city': 'Najaf',
        'region': 'Najaf',
        'country': 'Iraq',
        'isDefault': true,
      });

      expect(address.id, 'address-1');
      expect(address.city, 'Najaf');
      expect(address.isDefault, isTrue);
    });
  });

  group('Customer models', () {
    test('Cart parses the backend totalAmount shape', () {
      final cart = Cart.fromJson({
        'id': 'cart-1',
        'items': [
          {
            'id': 'item-1',
            'productId': 'product-1',
            'productName': 'Product',
            'unitPrice': 1000.5,
            'quantity': 2,
            'totalPrice': 2001,
          },
        ],
        'totalAmount': 2001,
      });

      expect(cart.items.length, 1);
      expect(cart.totalPrice, 2001);
      expect(cart.currency, isEmpty);
    });

    test('Order parses the backend totalAmount shape', () {
      final order = Order.fromJson({
        'id': 'order-1',
        'items': [],
        'totalAmount': 2000,
        'currency': 'IQD',
        'status': 'Pending',
        'createdAt': '2026-09-19T10:00:00Z',
      });

      expect(order.id, 'order-1');
      expect(order.totalPrice, 2000);
      expect(order.status, 'Pending');
    });

  });


  group('Phase 18-27 commerce models', () {
    test('Product variant catalog parses option dimensions and sellable variants', () {
      final catalog = ProductVariantCatalog.fromJson({
        'productId': 'product-1',
        'productName': 'Phone',
        'currency': 'IQD',
        'options': [
          {
            'id': 'option-1',
            'name': 'Storage',
            'position': 0,
            'isRequired': true,
            'values': [
              {'id': 'value-1', 'value': '128 GB', 'position': 0},
            ],
          },
        ],
        'variants': [
          {
            'id': 'variant-1',
            'sku': 'PHONE-128',
            'displayName': 'Phone 128 GB',
            'price': 1250000,
            'availableQuantity': 7,
            'trackInventory': true,
            'isActive': true,
            'options': [
              {
                'optionId': 'option-1',
                'optionName': 'Storage',
                'valueId': 'value-1',
                'value': '128 GB',
              },
            ],
            'images': [
              {
                'id': 'variant-image-1',
                'productId': 'product-1',
                'mediaAssetId': 'media-variant-1',
                'productVariantId': 'variant-1',
                'sortOrder': 1,
                'thumbnailUrl': '/api/sdk/commerce/catalog/products/product-1/images/media-variant-1/content?variant=Thumbnail',
              },
            ],
          },
        ],
      });

      expect(catalog.options.single.values.single.value, '128 GB');
      expect(catalog.variants.single.availableQuantity, 7);
      expect(catalog.variants.single.options.single.optionName, 'Storage');
      expect(catalog.variants.single.primaryImage?.mediaAssetId, 'media-variant-1');
    });

    test('Storefront promotion and product video DTOs parse backend fields', () {
      final promotion = StorefrontPromotion.fromJson({
        'id': 'promotion-1',
        'storeId': 'store-1',
        'name': 'Launch offer',
        'triggerType': 'Coupon',
        'discountType': 'Percentage',
        'discountValue': 10,
        'minimumOrderAmount': 10000,
        'currency': 'IQD',
        'productIds': ['product-1'],
      });
      final video = StorefrontProductVideo.fromJson({
        'mediaAssetId': 'media-1',
        'caption': 'Product demo',
        'sortOrder': 1,
        'durationMilliseconds': 15000,
        'width': 1080,
        'height': 1920,
        'contentUrl': '/api/sdk/commerce/catalog/products/product-1/videos/media-1/content',
        'posterUrl': '/api/sdk/commerce/catalog/products/product-1/videos/media-1/poster',
      });

      expect(promotion.discountValue, 10);
      expect(promotion.productIds, ['product-1']);
      expect(video.durationMilliseconds, 15000);
      expect(video.posterUrl, contains('/poster'));
    });

    test('Payment session and analytics DTOs parse current backend responses', () {
      final session = CommercePaymentSession.fromJson({
        'paymentAttemptId': 'attempt-1',
        'orderId': 'order-1',
        'provider': 'TestProvider',
        'status': 'Pending',
        'checkoutUrl': 'https://payments.example/checkout',
        'amount': 25000,
        'currency': 'IQD',
      });
      final analytics = CommerceAnalyticsDashboard.fromJson({
        'fromUtc': '2026-11-01T00:00:00Z',
        'toUtc': '2026-12-01T00:00:00Z',
        'ordersCount': 8,
        'cancelledOrdersCount': 1,
        'averageOrderValue': 32000,
        'grossSales': 256000,
        'discounts': 5000,
        'taxes': 12000,
        'shipping': 7000,
        'refunds': 3000,
        'netSales': 245000,
        'cancellationRate': 12.5,
        'refundRate': 1.2,
        'daily': [{'date': '2026-11-30', 'sales': 20000}],
        'topProducts': [{'productId': 'p-1', 'unitsSold': 4}],
        'stores': [],
        'coupons': [],
      });

      expect(session.paymentAttemptId, 'attempt-1');
      expect(session.checkoutUrl, startsWith('https://'));
      expect(analytics.ordersCount, 8);
      expect(analytics.daily.single['sales'], 20000);
    });

    test('Commerce list helper unwraps a paged response', () {
      final rows = commerceJsonList({
        'items': [
          {'id': 'carrier-1', 'name': 'Local Courier'},
        ],
        'totalCount': 1,
      });

      expect(rows.single['id'], 'carrier-1');
    });
  });

  group('Merchant catalog models', () {
    test('parses a merchant product DTO in camelCase and PascalCase', () {
      final camel = MerchantStoreProduct.fromJson({
        'id': 'product-1',
        'name': 'Phone',
        'price': 125000,
        'currency': 'IQD',
        'stockQuantity': 4,
        'trackInventory': true,
        'isActive': true,
        'hasVariants': true,
        'variantCount': 2,
        'variantStockQuantity': 7,
        'primaryMediaAssetId': 'merchant-media-1',
        'images': [
          {
            'id': 'merchant-image-1',
            'productId': 'product-1',
            'mediaAssetId': 'merchant-media-1',
            'sortOrder': 0,
          },
        ],
      });
      final pascal = MerchantStoreProduct.fromJson({
        'Id': 'product-2',
        'Name': 'Tablet',
        'Price': 250000,
        'Currency': 'IQD',
        'StockQuantity': 3,
        'TrackInventory': false,
        'IsActive': false,
      });

      expect(camel.name, 'Phone');
      expect(camel.hasVariants, isTrue);
      expect(camel.variantStockQuantity, 7);
      expect(camel.primaryImage?.mediaAssetId, 'merchant-media-1');
      expect(pascal.id, 'product-2');
      expect(pascal.trackInventory, isFalse);
      expect(pascal.isActive, isFalse);
    });

    test('parses merchant categories and inventory ledger rows', () {
      final category = MerchantProductCategory.fromJson({
        'Id': 'category-1',
        'Name': 'Electronics',
        'Slug': 'electronics',
        'SortOrder': 3,
        'IsActive': true,
      });
      final movement = MerchantInventoryMovement.fromJson({
        'id': 'movement-1',
        'quantityChange': 5,
        'balanceAfter': 17,
        'reason': 'Restock',
        'variantSku': 'PHONE-BLK',
        'variantName': 'Black',
      });

      expect(category.slug, 'electronics');
      expect(category.sortOrder, 3);
      expect(movement.quantityChange, 5);
      expect(movement.balanceAfter, 17);
      expect(movement.variantSku, 'PHONE-BLK');
    });

    test('parses merchant product video links and option value inputs', () {
      final video = MerchantProductVideo.fromJson({
        'id': 'link-1',
        'mediaAssetId': 'asset-1',
        'caption': 'Front view',
        'sortOrder': 1,
        'durationMilliseconds': 12000,
        'originalSizeBytes': 4096,
      });
      const value = MerchantProductOptionValueInput('Large', position: 2);

      expect(video.mediaAssetId, 'asset-1');
      expect(video.durationMilliseconds, 12000);
      expect(value.toJson(), {'Value': 'Large', 'Position': 2});
    });
  });

  group('Backend wire contracts', () {
    test('Review media serializes exact backend DTO field names and enum values', () {
      const media = CommerceReviewMediaInput(
        storedFileId: 'stored-file-1',
        mediaType: 'Image',
      );

      expect(media.toJson(), {
        'storedFileId': 'stored-file-1',
        'mediaType': 'Image',
      });
    });

    test('Review media supports video attachments with backend enum casing', () {
      const media = CommerceReviewMediaInput(
        storedFileId: 'stored-file-2',
        mediaType: 'Video',
      );

      expect(media.toJson()['mediaType'], 'Video');
    });
  });


  group('Merchant verification and delivery driver models', () {
    test('merchant verification profile keeps backend decision status and documents', () {
      final profile = MerchantVerificationProfile.fromJson({
        'Id': 'verification-1',
        'BusinessType': 'Company',
        'BusinessName': 'Babilo Store',
        'CountryCode': 'IQ',
        'City': 'Najaf',
        'AddressLine': 'Main street',
        'ContactName': 'Merchant',
        'ContactEmail': 'merchant@example.test',
        'ContactPhone': '+9647000000000',
        'Status': 'RequiresInformation',
        'SubmissionVersion': 2,
        'Documents': [
          {'Id': 'doc-1', 'DocumentType': 'Identity', 'StoredFileId': 'file-1', 'Status': 'Rejected'},
        ],
      });

      expect(profile.requiresInformation, isTrue);
      expect(profile.submissionVersion, 2);
      expect(profile.documents.single.documentType, 'Identity');
    });

    test('driver profile restores license details and assignment DTOs', () {
      final driver = DeliveryDriverProfile.fromJson({
        'id': 'driver-1',
        'fullName': 'Driver',
        'phone': '+9647000000000',
        'vehicleType': 'Motorcycle',
        'licenseNumber': 'LIC-001',
        'licenseExpiresAtUtc': '2027-12-31T00:00:00Z',
        'status': 'Approved',
        'availabilityStatus': 'Available',
        'createdAt': '2026-12-02T10:00:00Z',
        'documents': [],
      });
      final assignment = DeliveryAssignment.fromJson({
        'id': 'assignment-1',
        'shipmentId': 'shipment-1',
        'merchantOrderId': 'merchant-order-1',
        'shipmentStatus': 'LabelCreated',
        'assignmentStatus': 'Offered',
        'driverId': 'driver-1',
        'driverName': 'Driver',
        'assignedAtUtc': '2026-12-02T10:05:00Z',
      });

      expect(driver.licenseNumber, 'LIC-001');
      expect(driver.licenseExpiresAtUtc, isNotNull);
      expect(driver.isApproved, isTrue);
      expect(assignment.driverName, 'Driver');
      expect(assignment.assignmentStatus, 'Offered');
    });
  });


  group('Inventory ledger model', () {
    test('parses warehouse, reservation, idempotency and quarantine movement fields', () {
      final movement = MerchantInventoryMovement.fromJson({
        'id': 'movement-1',
        'quantityChange': -2,
        'balanceAfter': 8,
        'reason': 'Sale',
        'createdAt': '2026-12-07T10:00:00Z',
        'warehouseId': 'warehouse-1',
        'reservedQuantityChange': -2,
        'idempotencyKey': 'checkout-line-1',
        'quarantinedQuantityChange': 1,
      });
      expect(movement.warehouseId, 'warehouse-1');
      expect(movement.reservedQuantityChange, -2);
      expect(movement.idempotencyKey, 'checkout-line-1');
      expect(movement.quarantinedQuantityChange, 1);
    });
  });

}
