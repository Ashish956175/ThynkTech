import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/core/network/api_service.dart';

class UserProfileModel {
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String? businessName;
  final String? gstNumber;
  final String? panNumber;
  final String? billingAddress;
  final String? shippingAddress;
  final String? location;
  final int trustScore;
  final String verificationStatus;

  UserProfileModel({
    required this.email,
    required this.fullName,
    this.phoneNumber,
    this.businessName,
    this.gstNumber,
    this.panNumber,
    this.billingAddress,
    this.shippingAddress,
    this.location,
    required this.trustScore,
    required this.verificationStatus,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      email: json['email'],
      fullName: json['fullName'] ?? '',
      phoneNumber: json['phoneNumber'],
      businessName: json['businessName'],
      gstNumber: json['gstNumber'],
      panNumber: json['panNumber'],
      billingAddress: json['billingAddress'],
      shippingAddress: json['shippingAddress'],
      location: json['location'],
      trustScore: json['trustScore'] ?? 0,
      verificationStatus: json['verificationStatus'] ?? 'PENDING',
    );
  }
}

class ProfileRepository {
  final ApiService _api;
  ProfileRepository(this._api);

  Future<UserProfileModel> fetchProfile() async {
    final response = await _api.get('/profile');
    if (response.statusCode == 200) {
      return UserProfileModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to fetch profile');
  }

  Future<UserProfileModel> updateProfile(UserProfileModel profile) async {
    final response = await _api.post('/profile', {
      'fullName': profile.fullName,
      'phoneNumber': profile.phoneNumber,
      'businessName': profile.businessName,
      'gstNumber': profile.gstNumber,
      'panNumber': profile.panNumber,
      'billingAddress': profile.billingAddress,
      'shippingAddress': profile.shippingAddress,
      'location': profile.location,
    });
    if (response.statusCode == 200) {
      return UserProfileModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to update profile');
  }

  Future<UserProfileModel> submitForVerification() async {
    final response = await _api.post('/profile/verify-request', {});
    if (response.statusCode == 200) {
      return UserProfileModel.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to submit verification request');
  }
}

final profileRepoProvider = Provider((ref) => ProfileRepository(ref.watch(apiServiceProvider)));

final profileProvider = FutureProvider<UserProfileModel>((ref) async {
  return ref.watch(profileRepoProvider).fetchProfile();
});
