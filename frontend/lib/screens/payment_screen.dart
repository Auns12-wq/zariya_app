import 'package:flutter/material.dart';
import '../utils/theme.dart';

class PaymentScreen extends StatefulWidget {
  final double amount;
  final String charityName;

  const PaymentScreen({
    super.key,
    required this.amount,
    required this.charityName,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'jazzcash';
  bool _isProcessing = false;

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);
    // Simulate payment processing (API call)
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _isProcessing = false);

    // Show success dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Payment Successful'),
          content: Text('PKR ${widget.amount} paid via $_selectedMethod to ${widget.charityName}'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);      // close dialog
                Navigator.pop(context, true); // return true to previous screen
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Payment Method')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            RadioListTile<String>(
              title: const Row(children: [
                Text('JazzCash'),
                SizedBox(width: 10),
                Icon(Icons.phone_android),
              ]),
              value: 'jazzcash',
              groupValue: _selectedMethod,
              onChanged: (v) => setState(() => _selectedMethod = v!),
            ),
            RadioListTile<String>(
              title: const Row(children: [
                Text('Easypaisa'),
                SizedBox(width: 10),
                Icon(Icons.phone_iphone),
              ]),
              value: 'easypaisa',
              groupValue: _selectedMethod,
              onChanged: (v) => setState(() => _selectedMethod = v!),
            ),
            RadioListTile<String>(
              title: const Row(children: [
                Text('Bank Transfer'),
                SizedBox(width: 10),
                Icon(Icons.account_balance),
              ]),
              value: 'bank',
              groupValue: _selectedMethod,
              onChanged: (v) => setState(() => _selectedMethod = v!),
            ),
            const SizedBox(height: 40),
            if (_isProcessing)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: _processPayment,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppTheme.primaryGreen,
                ),
                child: const Text('Confirm Payment'),
              ),
          ],
        ),
      ),
    );
  }
}