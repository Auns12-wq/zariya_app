import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class PaymentService {
  static Future<Map<String, dynamic>> createPaymentIntent({
    required double amount,
    required String provider, // 'stripe', 'jazzcash', 'easypaisa'
    required int userId,
    required int charityId,
    required bool isAnonymous,
  }) async {
    final response = await http.post(
      Uri.parse('${Constants.baseUrl}/create-payment-intent'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'amount': amount,
        'provider': provider,
        'userId': userId,
        'charityId': charityId,
        'isAnonymous': isAnonymous,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to create payment intent');
    }
    return json.decode(response.body);
  }
}