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
  final int? sellerId;
  final String? sellerEmail;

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
    this.sellerId,
    this.sellerEmail,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? '';
    String fallbackImage = _resolveImage(name, json['imageUrl']);
    return ProductModel(
      id: json['id'],
      name: name,
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      moq: json['moq'] ?? 1,
      location: json['location'] ?? 'Unknown',
      deliveryEstimate: json['deliveryEstimate'] ?? '7 Days',
      imageUrl: fallbackImage,
      isVerified: json['verified'] ?? false,
      sellerId: json['sellerId'],
      sellerEmail: json['sellerEmail'],
    );
  }

  /// Returns a local asset path for known products, otherwise falls back to
  /// the server-provided URL or a default asset.
  static String _resolveImage(String name, dynamic serverUrl) {
    final lower = name.toLowerCase();
    if (lower.contains('air compressor')) {
      return 'assets/images/AirCompressor.jpg';
    }
    if (lower.contains('cnc') || lower.contains('lathe')) {
      return 'assets/images/cnclathe.png';
    }
    // Use server-provided URL if available, otherwise use CNC lathe as general fallback
    if (serverUrl != null && (serverUrl as String).isNotEmpty) {
      return serverUrl;
    }
    return 'assets/images/cnclathe.png';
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
