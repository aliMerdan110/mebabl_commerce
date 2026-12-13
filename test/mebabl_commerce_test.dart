import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_commerce/mebabl_commerce.dart';

void main() {
  group('Commerce API route contract', () {
    test('uses the canonical catalog, cart and checkout roots', () {
      expect(
        CommerceApiRoutes.catalogProducts,
        '/api/sdk/commerce/catalog/products',
      );
      expect(CommerceApiRoutes.cart, '/api/sdk/commerce/cart');
      expect(CommerceApiRoutes.cartItems, '/api/sdk/commerce/cart/items');
      expect(CommerceApiRoutes.checkout, '/api/sdk/commerce/checkout');
    });

    test('encodes resource identifiers in nested commerce routes', () {
      expect(
        CommerceApiRoutes.catalogProduct('product/one'),
        '/api/sdk/commerce/catalog/products/product%2Fone',
      );
      expect(
        CommerceApiRoutes.customerOrderTracking('order one'),
        '/api/sdk/commerce/orders/order%20one/tracking',
      );
      expect(
        CommerceApiRoutes.productImageContent('product-1', 'asset/one'),
        '/api/sdk/commerce/catalog/products/product-1/images/asset%2Fone/content',
      );
    });
  });

  group('Merchant membership model', () {
    test(
      'parses backend role and approval status without inferring access',
      () {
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
      },
    );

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
        'images': [
          {
            'id': 'image-link-1',
            'productId': 'product-1',
            'mediaAssetId': 'media-1',
            'sortOrder': 0,
          },
          {
            'id': 'image-link-2',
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
      expect(product.imageMediaAssetIds, ['media-1', 'media-2']);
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
    test(
      'Product variant catalog parses option dimensions and sellable variants',
      () {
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
                  'id': 'image-link-1',
                  'productId': 'product-1',
                  'mediaAssetId': 'media-1',
                  'sortOrder': 0,
                },
              ],
            },
          ],
        });

        expect(catalog.options.single.values.single.value, '128 GB');
        expect(catalog.variants.single.availableQuantity, 7);
        expect(catalog.variants.single.options.single.optionName, 'Storage');
      },
    );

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
        'contentUrl':
            '/api/sdk/commerce/catalog/products/product-1/videos/media-1/content',
        'posterUrl':
            '/api/sdk/commerce/catalog/products/product-1/videos/media-1/poster',
      });

      expect(promotion.discountValue, 10);
      expect(promotion.productIds, ['product-1']);
      expect(video.durationMilliseconds, 15000);
      expect(video.posterUrl, contains('/poster'));
    });

    test(
      'Payment session and analytics DTOs parse current backend responses',
      () {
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
          'daily': [
            {'date': '2026-11-30', 'sales': 20000},
          ],
          'topProducts': [
            {'productId': 'p-1', 'unitsSold': 4},
          ],
          'stores': [],
          'coupons': [],
        });

        expect(session.paymentAttemptId, 'attempt-1');
        expect(session.checkoutUrl, startsWith('https://'));
        expect(analytics.ordersCount, 8);
        expect(analytics.daily.single['sales'], 20000);
      },
    );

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
    test(
      'Review media serializes the unified MediaAsset contract and enum values',
      () {
        const media = CommerceReviewMediaInput(
          mediaAssetId: 'media-asset-1',
          mediaType: 'Image',
        );

        expect(media.toJson(), {
          'mediaAssetId': 'media-asset-1',
          'mediaType': 'Image',
        });
      },
    );

    test('storefront branding parses Project Media references', () {
      final store = StorefrontStore.fromJson({
        'id': 'store-1',
        'name': 'Babilo Store',
        'slug': 'babilo-store',
        'currency': 'IQD',
        'logoMediaAssetId': 'logo-asset',
        'bannerMediaAssetId': 'banner-asset',
      });

      expect(store.logoMediaAssetId, 'logo-asset');
      expect(store.bannerMediaAssetId, 'banner-asset');
    });

    test(
      'Review media supports video attachments with backend enum casing',
      () {
        const media = CommerceReviewMediaInput(
          mediaAssetId: 'media-asset-2',
          mediaType: 'Video',
        );

        expect(media.toJson()['mediaType'], 'Video');
      },
    );
  });

  group('Merchant verification and delivery driver models', () {
    test(
      'merchant verification profile keeps backend decision status and documents',
      () {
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
            {
              'Id': 'doc-1',
              'DocumentType': 'Identity',
              'MediaAssetId': 'media-asset-1',
              'Status': 'Rejected',
              'FileName': 'identity.pdf',
              'ContentType': 'application/pdf',
              'Size': 2048,
              'ContentUrl': '/private-link',
            },
          ],
        });

        expect(profile.requiresInformation, isTrue);
        expect(profile.submissionVersion, 2);
        expect(profile.documents.single.documentType, 'Identity');
        expect(profile.documents.single.mediaAssetId, 'media-asset-1');
        expect(profile.documents.single.fileName, 'identity.pdf');
        expect(profile.documents.single.contentUrl, '/private-link');
      },
    );

    test(
      'legacy verification and driver documents can omit MediaAsset references',
      () {
        final verification = MerchantVerificationDocument.fromJson({
          'id': 'legacy-verification-doc',
          'documentType': 'Identity',
          'status': 'Approved',
        });
        final driver = DeliveryDriverDocument.fromJson({
          'id': 'legacy-driver-doc',
          'documentType': 'License',
          'status': 'Approved',
        });

        expect(verification.mediaAssetId, isNull);
        expect(driver.mediaAssetId, isNull);
        expect(verification.contentUrl, isNull);
        expect(driver.contentUrl, isNull);
      },
    );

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

  group('Merchant access and Media V1 image models', () {
    test('parses effective store permissions without local role inference', () {
      final access = MerchantStoreAccess.fromJson({
        'storeId': 'store-1',
        'storeStatus': 'Active',
        'membershipStatus': 'Active',
        'role': 'Catalog',
        'isOwner': false,
        'permissions': {'catalog.manage': true, 'inventory.manage': false},
      });

      expect(access.role, 'Catalog');
      expect(access.isStoreActive, isTrue);
      expect(access.can('catalog.manage'), isTrue);
      expect(access.can('inventory.manage'), isFalse);
      expect(access.can('unknown.permission'), isFalse);
    });

    test('parses Media V1 product image DTOs', () {
      final image = CommerceProductImage.fromJson({
        'id': 'link-1',
        'productId': 'product-1',
        'mediaAssetId': 'asset-1',
        'productVariantId': 'variant-1',
        'altText': 'Front view',
        'sortOrder': 2,
        'width': 1200,
        'height': 1200,
        'contentUrl':
            '/api/sdk/commerce/catalog/products/product-1/images/asset-1/content',
      });

      expect(image.mediaAssetId, 'asset-1');
      expect(image.productVariantId, 'variant-1');
      expect(image.sortOrder, 2);
      expect(image.width, 1200);
    });

    test('parses variant images as Media V1 assets', () {
      final variant = ProductVariant.fromJson({
        'id': 'variant-1',
        'sku': 'SKU-1',
        'displayName': 'Black / Large',
        'price': 150,
        'trackInventory': true,
        'isActive': true,
        'options': [],
        'images': [
          {
            'id': 'image-link-1',
            'productId': 'product-1',
            'mediaAssetId': 'asset-variant-1',
            'sortOrder': 0,
          },
        ],
      });

      expect(variant.images.single.mediaAssetId, 'asset-variant-1');
      expect(variant.imageMediaAssetIds, ['asset-variant-1']);
    });

    test(
      'parses storefront and merchant image galleries using mediaAssetId',
      () {
        final product = Product.fromJson({
          'id': 'product-1',
          'name': 'Phone',
          'price': 100,
          'createdAt': '2026-12-07T00:00:00Z',
          'images': [
            {
              'id': 'link-1',
              'productId': 'product-1',
              'mediaAssetId': 'asset-1',
              'sortOrder': 0,
            },
          ],
        });
        final merchantProduct = MerchantStoreProduct.fromJson({
          'id': 'product-1',
          'name': 'Phone',
          'price': 100,
          'currency': 'IQD',
          'stockQuantity': 4,
          'trackInventory': true,
          'isActive': true,
          'primaryMediaAssetId': 'asset-1',
          'images': [
            {
              'id': 'link-1',
              'productId': 'product-1',
              'mediaAssetId': 'asset-1',
              'sortOrder': 0,
            },
          ],
        });

        expect(product.images.single.mediaAssetId, 'asset-1');
        expect(product.imageMediaAssetIds, ['asset-1']);
        expect(merchantProduct.primaryMediaAssetId, 'asset-1');
        expect(merchantProduct.images.single.id, 'link-1');
      },
    );
  });

  group('Backend contract DTOs', () {
    test('payment provider response is parsed as a provider object', () {
      final provider = CommercePaymentProvider.fromJson({
        'providerCode': 'ExamplePay',
        'displayName': 'Example Pay',
        'isSandbox': true,
      });
      expect(provider.providerCode, 'ExamplePay');
      expect(provider.displayName, 'Example Pay');
      expect(provider.isSandbox, isTrue);
    });

    test('customer, merchant and courier order DTOs match backend records', () {
      final customerOrder = CustomerCommerceOrder.fromJson({
        'id': 'order-1',
        'orderNumber': 'B-1002',
        'status': 'Processing',
        'paymentStatus': 'Pending',
        'fulfillmentStatus': 'Processing',
        'discountAmount': 500,
        'discountCode': 'SAVE',
        'totalAmount': 9500,
        'currency': 'IQD',
        'createdAt': '2026-12-08T00:00:00Z',
        'merchantOrders': [
          {
            'id': 'merchant-order-1',
            'storeId': 'store-1',
            'storeName': 'Store',
            'status': 'Accepted',
            'discountAmount': 500,
            'totalAmount': 9500,
            'currency': 'IQD',
          },
        ],
      });
      final merchantSummary = MerchantOrderSummary.fromJson({
        'id': 'merchant-order-1',
        'orderId': 'order-1',
        'orderNumber': 'B-1002',
        'storeId': 'store-1',
        'storeName': 'Store',
        'status': 'Accepted',
        'subtotal': 10000,
        'shippingAmount': 0,
        'discountAmount': 500,
        'totalAmount': 9500,
        'currency': 'IQD',
        'customerName': 'Customer',
        'customerPhone': '+9647000000000',
        'deliveryCity': 'Najaf',
        'itemCount': 2,
        'createdAt': '2026-12-08T00:00:00Z',
      });
      final merchantDetails = MerchantOrderDetails.fromJson({
        'id': 'merchant-order-1',
        'orderId': 'order-1',
        'orderNumber': 'B-1002',
        'storeId': 'store-1',
        'storeName': 'Store',
        'status': 'Accepted',
        'currency': 'IQD',
        'subtotal': 10000,
        'shippingAmount': 0,
        'discountAmount': 500,
        'totalAmount': 9500,
        'customerName': 'Customer',
        'customerPhone': '+9647000000000',
        'addressLine1': 'Main Street',
        'city': 'Najaf',
        'country': 'Iraq',
        'items': [
          {
            'productId': 'product-1',
            'productName': 'Phone',
            'quantity': 2,
            'unitPrice': 5000,
            'totalPrice': 10000,
            'discountAmount': 500,
          },
        ],
        'shipments': [],
      });
      final courierTask = AssignedDeliveryTask.fromJson({
        'shipmentId': 'shipment-1',
        'merchantOrderId': 'merchant-order-1',
        'orderId': 'order-1',
        'orderNumber': 'B-1002',
        'storeId': 'store-1',
        'storeName': 'Store',
        'carrier': 'Babilo Courier',
        'shipmentStatus': 'OutForDelivery',
        'amountDue': 9500,
        'currency': 'IQD',
        'recipientName': 'Customer',
        'recipientPhone': '+9647000000000',
        'addressLine1': 'Main Street',
        'city': 'Najaf',
        'country': 'Iraq',
        'items': [],
      });

      expect(customerOrder.merchantOrders.single.storeId, 'store-1');
      expect(merchantSummary.itemCount, 2);
      expect(merchantDetails.items.single.productName, 'Phone');
      expect(courierTask.shipmentStatus, 'OutForDelivery');
    });

    test('customer order tracking parses merchant shipments and history', () {
      final tracking = CommerceOrderTracking.fromJson({
        'id': 'order-1',
        'orderNumber': 'B-1001',
        'status': 'Shipped',
        'paymentStatus': 'Paid',
        'fulfillmentStatus': 'Shipped',
        'subtotal': 1000,
        'shippingAmount': 100,
        'discountAmount': 50,
        'totalAmount': 1050,
        'currency': 'IQD',
        'createdAt': '2026-12-07T10:00:00Z',
        'merchantOrders': [
          {
            'id': 'merchant-order-1',
            'storeId': 'store-1',
            'storeName': 'Store',
            'status': 'Shipped',
            'subtotal': 1000,
            'shippingAmount': 100,
            'discountAmount': 50,
            'totalAmount': 1050,
            'shipments': [
              {'id': 'shipment-1', 'carrier': 'Carrier', 'status': 'InTransit'},
            ],
          },
        ],
        'history': [
          {
            'id': 'event-1',
            'entityType': 'Order',
            'fromStatus': 'Pending',
            'toStatus': 'Shipped',
            'actorRole': 'Merchant',
            'createdAt': '2026-12-07T11:00:00Z',
          },
        ],
      });
      expect(tracking.merchantOrders.single.shipments.single.id, 'shipment-1');
      expect(tracking.history.single.toStatus, 'Shipped');
    });

    test('product gallery accepts only Media V1 identifiers', () {
      final product = Product.fromJson({
        'id': 'product-1',
        'name': 'Phone',
        'price': 100,
        'currency': 'IQD',
        'images': [
          {
            'id': 'link-1',
            'productId': 'product-1',
            'mediaAssetId': 'media-1',
            'sortOrder': 0,
          },
        ],
      });
      expect(product.imageMediaAssetIds, ['media-1']);
    });
  });

  group('Phase 53.3 media URL contract', () {
    String resolve(String value) =>
        Uri.parse('https://api.babilo.test/').resolve(value).toString();

    test('product and merchant image URLs use the injected resolver', () {
      final product = Product.fromJson({
        'id': 'product-1',
        'name': 'Phone',
        'price': 100,
        'images': [
          {
            'id': 'link-1',
            'productId': 'product-1',
            'mediaAssetId': 'asset-1',
            'sortOrder': 0,
            'contentUrl':
                '/api/sdk/commerce/catalog/products/product-1/images/asset-1/content?variant=ImageMedium',
          },
        ],
      }, resolveMediaUrl: resolve);

      final variant = ProductVariant.fromJson({
        'id': 'variant-1',
        'sku': 'SKU-1',
        'displayName': 'Blue',
        'price': 100,
        'trackInventory': true,
        'isActive': true,
        'options': [],
        'images': [
          {
            'id': 'link-2',
            'productId': 'product-1',
            'mediaAssetId': 'asset-2',
            'sortOrder': 0,
            'thumbnailUrl':
                '/api/sdk/commerce/catalog/products/product-1/images/asset-2/content?variant=Thumbnail',
          },
        ],
      }, resolveMediaUrl: resolve);

      final merchantProduct = MerchantStoreProduct.fromJson({
        'id': 'product-1',
        'name': 'Phone',
        'price': 100,
        'currency': 'IQD',
        'stockQuantity': 0,
        'trackInventory': true,
        'isActive': true,
        'images': [
          {
            'id': 'link-3',
            'productId': 'product-1',
            'mediaAssetId': 'asset-3',
            'sortOrder': 0,
            'largeUrl':
                'https://cdn.babilo.test/media/asset-3-large.jpg?sig=abc',
          },
        ],
      }, resolveMediaUrl: resolve);

      expect(
        product.images.single.contentUrl,
        'https://api.babilo.test/api/sdk/commerce/catalog/products/product-1/images/asset-1/content?variant=ImageMedium',
      );
      expect(
        variant.images.single.thumbnailUrl,
        'https://api.babilo.test/api/sdk/commerce/catalog/products/product-1/images/asset-2/content?variant=Thumbnail',
      );
      expect(
        merchantProduct.images.single.largeUrl,
        'https://cdn.babilo.test/media/asset-3-large.jpg?sig=abc',
      );
    });

    test(
      'product videos resolve backend relative links but preserve signed CDN URLs',
      () {
        final video = StorefrontProductVideo.fromJson({
          'mediaAssetId': 'video-1',
          'sortOrder': 0,
          'durationMilliseconds': 12000,
          'contentUrl':
              '/api/sdk/commerce/catalog/products/product-1/videos/video-1/content',
          'posterUrl': 'https://cdn.babilo.test/poster.jpg?signature=temporary',
        }, resolveUrl: resolve);

        expect(
          video.contentUrl,
          'https://api.babilo.test/api/sdk/commerce/catalog/products/product-1/videos/video-1/content',
        );
        expect(
          video.posterUrl,
          'https://cdn.babilo.test/poster.jpg?signature=temporary',
        );
      },
    );

    test('product pages propagate the same media URL resolver', () {
      final page = ProductPage.fromJson({
        'page': 1,
        'pageSize': 1,
        'totalCount': 1,
        'items': [
          {
            'id': 'product-1',
            'name': 'Phone',
            'price': 100,
            'images': [
              {
                'id': 'link-1',
                'productId': 'product-1',
                'mediaAssetId': 'asset-1',
                'sortOrder': 0,
                'thumbnailUrl': '/thumb.jpg',
              },
            ],
          },
        ],
      }, resolveMediaUrl: resolve);

      expect(
        page.items.single.images.single.thumbnailUrl,
        'https://api.babilo.test/thumb.jpg',
      );
    });
  });

  group('Product media relationship routes', () {
    test(
      'parses product image links without duplicating MediaAsset metadata',
      () {
        final image = CommerceProductImage.fromJson({
          'Id': 'image-link-1',
          'ProductId': 'product-1',
          'MediaAssetId': 'media-1',
          'SortOrder': 2,
          'Width': 1200,
          'Height': 900,
          'ThumbnailUrl': '/thumbnail',
          'ContentUrl': '/content',
          'LargeUrl': '/large',
        });

        expect(image.id, 'image-link-1');
        expect(image.mediaAssetId, 'media-1');
        expect(image.thumbnailUrl, '/thumbnail');
        expect(image.contentUrl, '/content');
        expect(image.largeUrl, '/large');
      },
    );

    test('parses merchant product video links', () {
      final video = MerchantProductVideo.fromJson({
        'Id': 'video-link-1',
        'MediaAssetId': 'media-video-1',
        'SortOrder': 1,
        'DurationMilliseconds': 18000,
        'OriginalSizeBytes': 1024,
      });

      expect(video.id, 'video-link-1');
      expect(video.mediaAssetId, 'media-video-1');
      expect(video.durationMilliseconds, 18000);
      expect(video.originalSizeBytes, 1024);
    });

    test(
      'uses Commerce routes only for linking and unlinking shared MediaAssets',
      () {
        expect(
          CommerceApiRoutes.merchantProductImages('store-1', 'product-1'),
          '/api/sdk/commerce/stores/store-1/products/product-1/images',
        );
        expect(
          CommerceApiRoutes.merchantProductImage(
            'store-1',
            'product-1',
            'link-1',
          ),
          '/api/sdk/commerce/stores/store-1/products/product-1/images/link-1',
        );
        expect(
          CommerceApiRoutes.merchantProductVideos('store-1', 'product-1'),
          '/api/sdk/commerce/stores/store-1/products/product-1/videos',
        );
      },
    );
  });
}
