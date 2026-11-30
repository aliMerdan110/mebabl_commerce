import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_commerce/mebabl_commerce.dart';

void main() {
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
        'imageStorageFileIds': ['image-1', 'image-2'],
        'hasVariants': true,
        'variantCount': 3,
        'priceRangeMax': 1600,
      });

      expect(product.id, 'product-1');
      expect(product.storeName, 'Babilo Store');
      expect(product.price, 1250.5);
      expect(product.hasVariants, isTrue);
      expect(product.imageStorageFileIds, ['image-1', 'image-2']);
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

    test('Purchase legacy model remains parseable', () {
      final purchase = Purchase.fromJson({
        'id': 'purchase-1',
        'orderId': 'order-1',
        'amount': 2000,
        'currency': 'IQD',
        'status': 'Completed',
        'createdAt': '2026-09-19T10:00:00Z',
      });

      expect(purchase.orderId, 'order-1');
      expect(purchase.status, 'Completed');
    });
  });
}
