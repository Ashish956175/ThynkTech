import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';

class RfqModel {
  final int id;
  final String productName;
  final String description;
  final int quantity;
  final String unit;
  final double targetPrice;
  final String location;
  final String status;
  final DateTime? deadline;
  final DateTime? createdAt;
  final int? buyerId;

  RfqModel({
    required this.id,
    required this.productName,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.targetPrice,
    required this.location,
    required this.status,
    this.deadline,
    this.createdAt,
    this.buyerId,
  });

  factory RfqModel.fromJson(Map<String, dynamic> json) {
    return RfqModel(
      id: json['id'],
      productName: json['productName'] ?? '',
      description: json['description'] ?? '',
      quantity: json['quantity'] ?? 0,
      unit: json['unit'] ?? 'Units',
      targetPrice: (json['targetPrice'] as num?)?.toDouble() ?? 0.0,
      location: json['location'] ?? 'Pune',
      status: json['status'] ?? 'OPEN',
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      buyerId: json['buyer'] != null ? json['buyer']['id'] : null,
    );
  }
}

class BidModel {
  final int id;
  final int rfqId;
  final int sellerId;
  final double amount;
  final String terms;
  final int deliveryDays;
  final DateTime? createdAt;

  BidModel({
    required this.id,
    required this.rfqId,
    required this.sellerId,
    required this.amount,
    required this.terms,
    required this.deliveryDays,
    this.createdAt,
  });

  factory BidModel.fromJson(Map<String, dynamic> json) {
    return BidModel(
      id: json['id'],
      rfqId: json['rfq'] != null ? json['rfq']['id'] : 0,
      sellerId: json['seller'] != null ? json['seller']['id'] : 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      terms: json['terms'] ?? '',
      deliveryDays: json['deliveryDays'] ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }
}

class RfqRepository {
  final ApiService _api;

  RfqRepository(this._api);

  Future<List<RfqModel>> fetchOpenRfqs() async {
    final response = await _api.get('/rfqs/open');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => RfqModel.fromJson(json)).toList();
    }
    throw Exception('Failed to load open RFQs');
  }

  Future<List<RfqModel>> fetchMyRfqs(int userId) async {
    final response = await _api.get('/rfqs/buyer/$userId');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => RfqModel.fromJson(json)).toList();
    }
    throw Exception('Failed to load my RFQs');
  }

  Future<RfqModel> postRfq(Map<String, dynamic> rfqData) async {
    final response = await _api.post('/rfqs', rfqData);
    if (response.statusCode == 200) {
      return RfqModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to post RFQ');
  }

  Future<BidModel> submitBid(int rfqId, Map<String, dynamic> bidData) async {
    final response = await _api.post('/rfqs/$rfqId/bids', bidData);
    if (response.statusCode == 200) {
      return BidModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to submit bid');
  }

  Future<List<BidModel>> fetchBidsForRfq(int rfqId) async {
    final response = await _api.get('/rfqs/$rfqId/bids');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => BidModel.fromJson(json)).toList();
    }
    throw Exception('Failed to load bids');
  }
}

final rfqRepoProvider = Provider((ref) => RfqRepository(ref.watch(apiServiceProvider)));

final openRfqsProvider = FutureProvider<List<RfqModel>>((ref) async {
  return ref.watch(rfqRepoProvider).fetchOpenRfqs();
});

final myRfqsProvider = FutureProvider<List<RfqModel>>((ref) async {
  final user = ref.watch(userProvider);
  if (user == null) return [];
  return ref.watch(rfqRepoProvider).fetchMyRfqs(user.id);
});
