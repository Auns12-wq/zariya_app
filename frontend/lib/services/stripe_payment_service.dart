import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../utils/constants.dart';

class StripePaymentService {
  static Future<bool> processDonation({
    required double amount,
    required int userId,
    required int charityId,
    required bool isAnonymous,
    required BuildContext context,
  }) async {
    try {
      // 1. Get payment URL from backend
      final response = await http.post(
        Uri.parse('${Constants.baseUrl}/create-payment-intent'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'amount': amount,
          'provider': 'stripe',
          'userId': userId,
          'charityId': charityId,
          'isAnonymous': isAnonymous,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.body}');
      }

      final data = json.decode(response.body);
      final paymentUrl = data['paymentUrl'];

      if (paymentUrl == null || paymentUrl.isEmpty) {
        throw Exception('No payment URL returned from server');
      }

      // 2. Open WebView for Stripe Checkout
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => StripeWebViewScreen(
            paymentUrl: paymentUrl,
            onSuccess: () async {
              // 3. Record donation after successful payment
              final recordResponse = await http.post(
                Uri.parse('${Constants.baseUrl}/donate'),
                headers: {'Content-Type': 'application/json'},
                body: json.encode({
                  'user_id': userId,
                  'charity_id': charityId,
                  'amount': amount,
                  'is_anonymous': isAnonymous,
                  'payment_method': 'stripe',
                }),
              );
              final recordData = json.decode(recordResponse.body);
              return recordData['success'] == true;
            },
          ),
        ),
      );

      return result ?? false;
    } catch (e) {
      print('Stripe payment error: $e');
      return false;
    }
  }
}

// WebView screen for Stripe Checkout
class StripeWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final Future<bool> Function() onSuccess;

  const StripeWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.onSuccess,
  });

  @override
  State<StripeWebViewScreen> createState() => _StripeWebViewScreenState();
}

class _StripeWebViewScreenState extends State<StripeWebViewScreen> {
  late final WebViewController _controller;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) async {
            // Check if payment completed (Stripe returns to a success URL)
            if (url.contains('success') || url.contains('thank-you') || url.contains('payment_intent')) {
              if (!_isProcessing) {
                setState(() => _isProcessing = true);
                final success = await widget.onSuccess();
                if (success && mounted) {
                  Navigator.pop(context, true);
                } else {
                  setState(() => _isProcessing = false);
                }
              }
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stripe Checkout')),
      body: WebViewWidget(controller: _controller),
    );
  }
}