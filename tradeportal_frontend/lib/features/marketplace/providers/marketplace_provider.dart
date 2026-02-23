import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';

class ProductModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final int moq;
  final String location;
  final String deliveryEstimate;
  final String imageUrl;
  final bool isVerified;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.moq,
    required this.location,
    required this.deliveryEstimate,
    required this.imageUrl,
    required this.isVerified,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      moq: json['moq'] ?? 1,
      location: json['location'] ?? 'Unknown',
      deliveryEstimate: json['deliveryEstimate'] ?? '7 Days',
      imageUrl: json['imageUrl'] ?? 'https://images.unsplash.com/photo-1581092160562-40aa08e78837?auto=format&fit=crop&q=80',
      isVerified: json['verified'] ?? false,
    );
  }
}

class MarketplaceRepository {
  final ApiService _api;

  MarketplaceRepository(this._api);

  Future<List<ProductModel>> fetchProducts({String? search}) async {
    final query = search != null ? '?search=$search' : '';
    final response = await _api.get('/marketplace/products$query');
    
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => ProductModel.fromJson(json)).toList();
    }
    throw Exception('Failed to load products (HTTP ${response.statusCode})');
  }
}

final marketplaceRepoProvider = Provider((ref) => MarketplaceRepository(ref.watch(apiServiceProvider)));

final productsProvider = FutureProvider.family<List<ProductModel>, String?>((ref, search) async {
  ref.watch(userProvider); // Ensure re-fetch when session changes
  return ref.watch(marketplaceRepoProvider).fetchProducts(search: search);
});
