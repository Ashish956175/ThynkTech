import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UserRole { buyer, seller, admin }

class UserSession {
  final int id;
  final String email;
  final UserRole role;
  final String subscriptionTier;
  final String? token;

  UserSession({
    required this.id,
    required this.email,
    required this.role,
    this.subscriptionTier = 'FREE',
    this.token,
  });

  UserSession copyWith({
    int? id,
    String? email,
    UserRole? role,
    String? subscriptionTier,
    String? token,
  }) {
    return UserSession(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      token: token ?? this.token,
    );
  }
}

final userProvider = StateProvider<UserSession?>((ref) {
  return null; // Sign out by default for production flow
});
