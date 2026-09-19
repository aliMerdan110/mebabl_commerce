import 'package:flutter_test/flutter_test.dart';
import 'package:mebabl_commerce/mebabl_commerce.dart';

void main() {
  test('Product parses JSON', () {
    final product = Product.fromJson({
      'id': 'product-1',
      'name': 'Product',
      'description': 'Description',
      'price': 1000,
      'currency': 'USD',
      'stockQuantity': 10,
      'isActive': true,
      'createdAt': '2026-09-19T10:00:00Z',
    });

    expect(product.id, 'product-1');
    expect(product.price, 1000);
    expect(product.stockQuantity, 10);
  });

  test('Cart parses JSON', () {
    final cart = Cart.fromJson({
      'id': 'cart-1',
      'items': [
        {
          'id': 'item-1',
          'productId': 'product-1',
          'productName': 'Product',
          'unitPrice': 1000,
          'quantity': 2,
          'totalPrice': 2000,
        },
      ],
      'totalPrice': 2000,
      'currency': 'USD',
    });

    expect(cart.items.length, 1);
    expect(cart.totalPrice, 2000);
  });

  test('Order parses JSON', () {
    final order = Order.fromJson({
      'id': 'order-1',
      'items': [],
      'totalPrice': 2000,
      'currency': 'USD',
      'status': 'Pending',
      'createdAt': '2026-09-19T10:00:00Z',
    });

    expect(order.id, 'order-1');
    expect(order.status, 'Pending');
  });

  test('Purchase parses JSON', () {
    final purchase = Purchase.fromJson({
      'id': 'purchase-1',
      'orderId': 'order-1',
      'amount': 2000,
      'currency': 'USD',
      'status': 'Completed',
      'createdAt': '2026-09-19T10:00:00Z',
    });

    expect(purchase.orderId, 'order-1');
    expect(purchase.status, 'Completed');
  });
}
