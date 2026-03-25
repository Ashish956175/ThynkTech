import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradeportal_frontend/shared/providers/user_provider.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8080/api/v1';
  
  String? _token;

  void updateToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<http.Response> get(String path) async {
    print('ApiService: GET $baseUrl$path');
    final response = await http.get(Uri.parse('$baseUrl$path'), headers: _headers);
    print('ApiService: GET $path finished with status ${response.statusCode}');
    return response;
  }

  Future<http.Response> post(String path, dynamic data) async {
    print('ApiService: POST $baseUrl$path');
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
      body: jsonEncode(data),
    );
    print('ApiService: POST $path finished with status ${response.statusCode}');
    return response;
  }

  Future<http.Response> patch(String path, [dynamic data]) async {
    print('ApiService: PATCH $baseUrl$path');
    final response = await http.patch(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
      body: data != null ? jsonEncode(data) : null,
    );
    print('ApiService: PATCH $path finished with status ${response.statusCode}');
    return response;
  }

  Future<http.Response> put(String path, dynamic data) async {
    print('ApiService: PUT $baseUrl$path');
    final response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
      body: jsonEncode(data),
    );
    print('ApiService: PUT $path finished with status ${response.statusCode}');
    return response;
  }
}

final apiServiceProvider = Provider<ApiService>((ref) {
  final api = ApiService();
  // Auto-sync token whenever the session changes
  final token = ref.watch(userProvider)?.token;
  api.updateToken(token);
  return api;
});

class AuthRepository {
  final ApiService _api;
  final WidgetRef _ref;

  AuthRepository(this._api, this._ref);

  Future<bool> login(String email, String password) async {
    try {
      final response = await _api.post('/auth/login', {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _api.updateToken(data['token']);
        
        final session = UserSession(
          id: data['id'] ?? 0,
          email: data['email'],
          role: _mapRole(data['role']),
          token: data['token'],
        );
        
        _ref.read(userProvider.notifier).state = session;
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String businessName,
    required String location,
    required UserRole role,
  }) async {
    try {
      final response = await _api.post('/auth/register', {
        'email': email,
        'password': password,
        'businessName': businessName,
        'location': location,
        'role': role.name.toUpperCase(),
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _api.updateToken(data['token']);
        
        final session = UserSession(
          id: data['id'] ?? 0,
          email: data['email'],
          role: _mapRole(data['role']),
          token: data['token'],
        );
        
        _ref.read(userProvider.notifier).state = session;
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  UserRole _mapRole(String role) {
    switch (role) {
      case 'ADMIN': return UserRole.admin;
      case 'SELLER': return UserRole.seller;
      default: return UserRole.buyer;
    }
  }
}

final authRepositoryProvider = Provider((ref) {
  final api = ref.watch(apiServiceProvider);
  // Note: We need a way to access ref inside repository if we want it to update userProvider directly
  // Alternatively, just return the data and let the screen update it.
  // For simplicity here, we'll return the session data in the future calls.
  return AuthRepository(api, null as dynamic); // Fixed below
});

// Better structure for AuthRepository to avoid circular dependency
class AuthRepositoryV2 {
  final ApiService _api;

  AuthRepositoryV2(this._api);

  Future<UserSession?> authenticate(String email, String password) async {
    final response = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _api.updateToken(data['token']);
      return UserSession(
        id: data['id'] ?? 0,
        email: data['email'],
        role: _mapRole(data['role']),
        token: data['token'],
      );
    }
    return null;
  }

  Future<UserSession?> register({
    required String email,
    required String password,
    required String businessName,
    required String location,
    required UserRole role,
  }) async {
    final response = await _api.post('/auth/register', {
      'email': email,
      'password': password,
      'businessName': businessName,
      'location': location,
      'role': role.name.toUpperCase(),
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _api.updateToken(data['token']);
      return UserSession(
        id: data['id'] ?? 0,
        email: data['email'],
        role: _mapRole(data['role']),
        token: data['token'],
      );
    }
    return null;
  }
  
  UserRole _mapRole(String role) {
    switch (role) {
      case 'ADMIN': return UserRole.admin;
      case 'SELLER': return UserRole.seller;
      default: return UserRole.buyer;
    }
  }
}

final authRepoProvider = Provider((ref) => AuthRepositoryV2(ref.watch(apiServiceProvider)));
