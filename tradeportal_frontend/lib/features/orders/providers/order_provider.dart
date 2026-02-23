import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/features/marketplace/providers/marketplace_provider.dart';

class OrderModel {
  final int id;
  final ProductModel product;
  final int quantity;
  final double totalAmount;
  final String status;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.product,
    required this.quantity,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      product: ProductModel.fromJson(json['product']),
      quantity: json['quantity'],
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'],
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class OrderRepository {
  final ApiService _api;

  OrderRepository(this._api);

  Future<OrderModel> placeOrder(int productId, int quantity) async {
    final response = await _api.post('/orders/place?productId=$productId&quantity=$quantity', {});
    
    if (response.statusCode == 200) {
      return OrderModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to place order');
  }

  Future<List<OrderModel>> getHistory(bool isSeller) async {
    final endpoint = isSeller ? '/orders/history/seller' : '/orders/history/buyer';
    final response = await _api.get(endpoint);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => OrderModel.fromJson(json)).toList();
    }
    throw Exception('Failed to load order history');
  }
}

final orderRepoProvider = Provider((ref) => OrderRepository(ref.watch(apiServiceProvider)));

final orderHistoryProvider = FutureProvider.family<List<OrderModel>, bool>((ref, isSeller) async {
  return ref.watch(orderRepoProvider).getHistory(isSeller);
});
