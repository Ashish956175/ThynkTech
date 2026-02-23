import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';

class AdminUserModel {
  final int id;
  final String email;
  final String fullName;
  final UserRole role;
  final String verificationStatus;
  final bool isBlacklisted;
  final String? businessName;
  final String? location;
  final int trustScore;

  AdminUserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.verificationStatus,
    required this.isBlacklisted,
    this.businessName,
    this.location,
    required this.trustScore,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    return AdminUserModel(
      id: json['id'],
      email: json['email'],
      fullName: json['fullName'] ?? '',
      role: _parseRole(json['role']),
      verificationStatus: json['verificationStatus'] ?? 'PENDING',
      isBlacklisted: json['blacklisted'] ?? false,
      businessName: json['businessProfile'] != null ? json['businessProfile']['businessName'] : null,
      location: json['businessProfile'] != null ? json['businessProfile']['location'] : null,
      trustScore: json['trustScore'] ?? 0,
    );
  }

  static UserRole _parseRole(String role) {
    switch (role) {
      case 'ADMIN': return UserRole.admin;
      case 'SELLER': return UserRole.seller;
      default: return UserRole.buyer;
    }
  }
}

class AdminRepository {
  final ApiService _api;

  AdminRepository(this._api);

  Future<List<AdminUserModel>> fetchPendingUsers() async {
    final response = await _api.get('/admin/users/pending');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((u) => AdminUserModel.fromJson(u)).toList();
    }
    throw Exception('Failed to fetch pending users');
  }

  Future<void> verifyUser(int userId, bool approve) async {
    await _api.post('/admin/users/$userId/verify?approve=$approve', {});
  }

  Future<void> blacklistUser(int userId) async {
    await _api.post('/admin/users/$userId/blacklist', {});
  }
}

final adminRepoProvider = Provider((ref) => AdminRepository(ref.watch(apiServiceProvider)));

final pendingUsersProvider = FutureProvider<List<AdminUserModel>>((ref) async {
  return ref.watch(adminRepoProvider).fetchPendingUsers();
});

class SystemHealthModel {
  final int totalMemory;
  final int usedMemory;
  final int activeThreads;
  final bool dbConnected;
  final String uptime;
  final int totalUsers;
  final int pendingVerifications;

  SystemHealthModel({
    required this.totalMemory,
    required this.usedMemory,
    required this.activeThreads,
    required this.dbConnected,
    required this.uptime,
    required this.totalUsers,
    required this.pendingVerifications,
  });

  factory SystemHealthModel.fromJson(Map<String, dynamic> json) {
    return SystemHealthModel(
      totalMemory: json['totalMemory'],
      usedMemory: json['freeMemory'], // Backend returns used as 'freeMemory' in DTO, need to align or rename
      activeThreads: json['activeThreads'],
      dbConnected: json['dbConnected'],
      uptime: json['uptime'],
      totalUsers: (json['totalUsers'] as num).toInt(),
      pendingVerifications: (json['pendingVerifications'] as num).toInt(),
    );
  }
}

extension AdminRepoHealth on AdminRepository {
  Future<SystemHealthModel> fetchSystemHealth() async {
    final response = await _api.get('/admin/system/health');
    if (response.statusCode == 200) {
      return SystemHealthModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch system health');
  }
}

final systemHealthProvider = FutureProvider<SystemHealthModel>((ref) async {
  return ref.watch(adminRepoProvider).fetchSystemHealth();
});
