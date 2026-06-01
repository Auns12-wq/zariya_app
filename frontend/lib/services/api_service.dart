import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/charity.dart';
import '../models/user.dart';
import '../utils/constants.dart';
import '../services/auth_service.dart';

class ApiService {
  // Helper to safely parse JSON and convert numeric strings to numbers
  dynamic _parseJson(String body) {
    return json.decode(body, reviver: (key, value) {
      // Convert string numbers to double
      if (value is String && _isNumeric(value)) {
        return double.parse(value);
      }
      return value;
    });
  }

  bool _isNumeric(String str) {
    return double.tryParse(str) != null;
  }

  // ✅ IMPROVED _request method with timeout and better error handling
  Future<dynamic> _request(String endpoint,
      {Map<String, dynamic>? body, String method = 'GET'}) async {
    final url = Uri.parse('${Constants.baseUrl}$endpoint');
    final headers = {'Content-Type': 'application/json'};

    if (endpoint.startsWith('/admin')) {
      final userId = await AuthService.getUserId();
      if (userId != null) {
        headers['user-id'] = userId.toString();
      }
    }

    http.Response response;
    try {
      if (method == 'POST') {
        response = await http
            .post(url, headers: headers, body: json.encode(body))
            .timeout(const Duration(seconds: 10));
      } else if (method == 'PUT') {
        response = await http
            .put(url, headers: headers, body: json.encode(body))
            .timeout(const Duration(seconds: 10));
      } else if (method == 'DELETE') {
        response = await http
            .delete(url, headers: headers)
            .timeout(const Duration(seconds: 10));
      } else {
        response = await http
            .get(url, headers: headers)
            .timeout(const Duration(seconds: 10));
      }
    } on TimeoutException {
      throw Exception('Connection timeout. Please check your internet.');
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _parseJson(response.body);
    } else {
      throw Exception('Server error: ${response.statusCode} - ${response.body}');
    }
  }

  // ---------- Auth ----------
  Future<User> register(String fullName, String email, String password) async {
    final data = await _request('/register', method: 'POST', body: {
      'full_name': fullName,
      'email': email,
      'password': password,
    });
    if (data['success'] == true) {
      return login(email, password);
    }
    throw Exception('Registration failed');
  }

  Future<User> login(String email, String password) async {
    final data = await _request('/login', method: 'POST', body: {
      'email': email,
      'password': password,
    });
    if (data['success'] == true) {
      return User.fromJson(data['user']);
    }
    throw Exception('Invalid credentials');
  }

  // ---------- NGOs & Recommendations ----------
  Future<List<Charity>> getRecommendations(int userId) async {
    final data = await _request('/recommendations/$userId');
    if (data is List) {
      List<Charity> list = data.map((j) => Charity.fromJson(j)).toList();
      list.shuffle();
      return list;
    }
    return [];
  }

  Future<List<Charity>> getGeneralNGOs() async {
    final data = await _request('/ngos/general');
    if (data is List) return data.map((j) => Charity.fromJson(j)).toList();
    return [];
  }

  Future<List<Charity>> getNGOsByCategory(String category) async {
    final data = await _request('/ngos/category/$category');
    if (data is List) return data.map((j) => Charity.fromJson(j)).toList();
    return [];
  }

  Future<List<Charity>> searchNGOs(String query) async {
    final data = await _request('/ngos/search?q=$query');
    if (data is List) return data.map((j) => Charity.fromJson(j)).toList();
    return [];
  }

  Future<Charity> getNGO(int id) async {
    final data = await _request('/ngos/$id');
    return Charity.fromJson(data);
  }

  // ---------- Donations ----------
  Future<bool> donate(int userId, int charityId, double amount,
      {bool isAnonymous = false, String paymentMethod = 'stripe'}) async {
    final data = await _request('/donate', method: 'POST', body: {
      'user_id': userId,
      'charity_id': charityId,
      'amount': amount,
      'is_anonymous': isAnonymous,
      'payment_method': paymentMethod,
    });
    return data['success'] == true;
  }

  Future<List<dynamic>> getDonationHistory(int userId) async {
    return await _request('/history/$userId');
  }

  // ---------- User Profile ----------
  Future<User> getProfile(int userId) async {
    final data = await _request('/profile/$userId');
    return User.fromJson(data);
  }

  Future<List<String>> getCategories() async {
    final data = await _request('/categories');
    if (data is List) return List<String>.from(data);
    return [];
  }

  // ---------- Admin Methods ----------
  Future<List<dynamic>> getAllNGOsAdmin() async {
    return await _request('/admin/ngos', method: 'GET');
  }

  Future<bool> createNGO(Map<String, dynamic> ngoData) async {
    final data = await _request('/admin/ngos', method: 'POST', body: ngoData);
    return data['success'] == true;
  }

  Future<bool> updateNGO(int id, Map<String, dynamic> ngoData) async {
    final data = await _request('/admin/ngos/$id', method: 'PUT', body: ngoData);
    return data['success'] == true;
  }

  Future<bool> deleteNGO(int id) async {
    final data = await _request('/admin/ngos/$id', method: 'DELETE');
    return data['success'] == true;
  }

  Future<List<dynamic>> getAllDonationsAdmin() async {
    return await _request('/admin/donations', method: 'GET');
  }

  Future<List<dynamic>> getNGOStats() async {
    return await _request('/admin/ngo-stats', method: 'GET');
  }

  Future<double> getMonthlyTotal() async {
    final data = await _request('/admin/monthly-total', method: 'GET');
    return data['total'] ?? 0.0;
  }
}