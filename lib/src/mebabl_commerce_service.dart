import 'package:mebabl_commerce/models/cart.dart';
import 'package:mebabl_commerce/models/order.dart';
import 'package:mebabl_commerce/models/product.dart';
import 'package:mebabl_commerce/models/purchase.dart';
import 'package:mebabl_core/mebabl_core.dart';


class MebablCommerceService {
  final MebablCore core;

  const MebablCommerceService({
    required this.core,
  });

  Future<List<Product>> getProducts({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await core.http.get(
      '/api/sdk/commerce/products',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
    );

    final data = response.data as List<dynamic>;

    return data
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Product> getProduct(String productId) async {
    final response = await core.http.get(
      '/api/sdk/commerce/products/$productId',
    );

    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Cart> getCart() async {
    final response = await core.http.get(
      '/api/sdk/commerce/cart',
    );

    return Cart.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Cart> addToCart({
    required String productId,
    required int quantity,
  }) async {
    final response = await core.http.post(
      '/api/sdk/commerce/cart/items',
      data: {
        'productId': productId,
        'quantity': quantity,
      },
    );

    return Cart.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Cart> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    final response = await core.http.patch(
      '/api/sdk/commerce/cart/items/$itemId',
      data: {
        'quantity': quantity,
      },
    );

    return Cart.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> removeCartItem(String itemId) async {
    await core.http.delete(
      '/api/sdk/commerce/cart/items/$itemId',
    );
  }

  Future<Order> createOrder() async {
    final response = await core.http.post(
      '/api/sdk/commerce/orders',
    );

    return Order.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<Order>> getOrders({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await core.http.get(
      '/api/sdk/commerce/orders',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
    );

    final data = response.data as List<dynamic>;

    return data
        .map((item) => Order.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Order> getOrder(String orderId) async {
    final response = await core.http.get(
      '/api/sdk/commerce/orders/$orderId',
    );

    return Order.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Purchase> purchase(String orderId) async {
    final response = await core.http.post(
      '/api/sdk/commerce/orders/$orderId/purchase',
    );

    return Purchase.fromJson(response.data as Map<String, dynamic>);
  }
}