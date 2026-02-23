import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart' as dio;
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/features/marketplace/providers/marketplace_provider.dart';

class InventoryRepository {
  final ApiService _api;
  final dio.Dio _dio = dio.Dio();

  InventoryRepository(this._api);

  Future<String> uploadImage(List<int> bytes, String fileName) async {
    final formData = dio.FormData.fromMap({
      'file': dio.MultipartFile.fromBytes(bytes, filename: fileName),
    });

    final response = await _dio.post(
      'http://127.0.0.1:8080/api/v1/inventory/upload-image',
      data: formData,
    );

    if (response.statusCode == 200) {
      return response.data['url'];
    }
    throw Exception('Failed to upload image');
  }

  Future<void> listProduct({
    required String name,
    required String description,
    required double price,
    required int moq,
    required String location,
    required String category,
    String? imageUrl,
  }) async {
    final response = await _api.post('/inventory/products', {
      'name': name,
      'description': description,
      'price': price,
      'moq': moq,
      'location': location,
      'deliveryEstimate': '3-5 Days',
      'imageUrl': imageUrl ?? 'https://images.unsplash.com/photo-1581091226825-a6a2a5aee158?w=500&q=80',
    });

    if (response.statusCode != 200) {
      throw Exception('Failed to list product');
    }
  }

  Future<Map<String, dynamic>> fetchStats() async {
    final response = await _api.get('/inventory/stats');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to fetch inventory stats');
  }
}

final inventoryRepoProvider = Provider((ref) => InventoryRepository(ref.watch(apiServiceProvider)));

final inventoryStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(inventoryRepoProvider).fetchStats();
});
