import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/charity.dart';
import '../services/api_service.dart';
import '../services/stripe_payment_service.dart';   // ✅ added for real Stripe
import '../utils/theme.dart';
import 'login_screen.dart';

class CharityDetailScreen extends StatefulWidget {
  final Charity charity;
  final int? userId;
  final VoidCallback onDonateSuccess;

  const CharityDetailScreen({
    super.key,
    required this.charity,
    this.userId,
    required this.onDonateSuccess,
  });

  @override
  State<CharityDetailScreen> createState() => _CharityDetailScreenState();
}

class _CharityDetailScreenState extends State<CharityDetailScreen> {
  final ApiService _api = ApiService();
  double _amount = 500;
  bool _isAnonymous = false;
  bool _isProcessingPayment = false;

  // ----------------------------------------------
  // Payment method dialog
  // ----------------------------------------------
  void _showPaymentMethodDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Payment Method'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.credit_card, color: Colors.blue),
              title: const Text('Credit/Debit Card (Stripe)'),
              onTap: () {
                Navigator.pop(context);
                _processDonation('stripe');
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone_android, color: Colors.green),
              title: const Text('JazzCash'),
              onTap: () {
                Navigator.pop(context);
                _showUnavailableDialog('JazzCash');
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone_iphone, color: Colors.orange),
              title: const Text('EasyPaisa'),
              onTap: () {
                Navigator.pop(context);
                _showUnavailableDialog('EasyPaisa');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showUnavailableDialog(String method) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$method Not Available'),
        content: Text('$method payment is currently unavailable. Please use Stripe or try again later.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------
  // Process donation with the chosen payment method (UPDATED with context)
  // ----------------------------------------------
  Future<void> _processDonation(String paymentMethod) async {
    if (widget.userId == null) {
      _showLoginDialog();
      return;
    }

    setState(() => _isProcessingPayment = true);
    try {
      bool success = false;

      if (paymentMethod == 'stripe') {
        // ✅ Real Stripe payment flow – context passed to service
        success = await StripePaymentService.processDonation(
          amount: _amount,
          userId: widget.userId!,
          charityId: widget.charity.charityId,
          isAnonymous: _isAnonymous,
          context: context,  // 👈 context passed here
        );
      } else if (paymentMethod == 'jazzcash' || paymentMethod == 'easypaisa') {
        _showUnavailableDialog(paymentMethod == 'jazzcash' ? 'JazzCash' : 'EasyPaisa');
        setState(() => _isProcessingPayment = false);
        return;
      } else {
        // Fallback to direct API call (should not happen with current options)
        success = await _api.donate(
          widget.userId!,
          widget.charity.charityId,
          _amount,
          isAnonymous: _isAnonymous,
          paymentMethod: paymentMethod,
        );
      }

      if (success && mounted) {
        _showSuccessDialog();
        widget.onDonateSuccess(); // refresh parent screen
        Navigator.pop(context);   // close detail screen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessingPayment = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thank You!'),
        content: Text('Your donation of PKR ${_amount.toStringAsFixed(0)} to ${widget.charity.name} was successful.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text('You need to login to donate.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------
  // Build method
  // ----------------------------------------------
  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(symbol: 'PKR ', decimalDigits: 0);
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/images/logo.png', width: 50, height: 50),
        ),
        title: const Text('ذریعہ'),
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.black,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Hero(
                    tag: 'ngo_${widget.charity.charityId}',
                    child: Text(widget.charity.imageEmoji, style: const TextStyle(fontSize: 48)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      widget.charity.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Text(widget.charity.description ?? 'No description available'),
                const SizedBox(height: 12),
                Row(children: [
                  const Icon(Icons.location_on, size: 16),
                  const SizedBox(width: 4),
                  Text(widget.charity.location ?? 'Location not specified'),
                ]),
                const SizedBox(height: 16),
                LinearProgressIndicator(value: widget.charity.progress.clamp(0.0, 1.0)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Raised: ${format.format(widget.charity.totalRaised)}'),
                    Text('Goal: ${format.format(widget.charity.goalAmount)}'),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('💡 ${widget.charity.impactDescription ?? 'Help make a difference'}'),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Donation Amount',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  children: [500, 1000, 2500, 5000].map((a) {
                    return ChoiceChip(
                      label: Text('PKR $a'),
                      selected: _amount == a,
                      onSelected: (_) => setState(() => _amount = a.toDouble()),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(labelText: 'Custom amount (PKR)'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => setState(() => _amount = double.tryParse(v) ?? 0),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Donate anonymously'),
                  value: _isAnonymous,
                  onChanged: (v) => setState(() => _isAnonymous = v),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isProcessingPayment ? null : _showPaymentMethodDialog,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: AppTheme.primaryGreen,
                  ),
                  child: _isProcessingPayment
                      ? const CircularProgressIndicator()
                      : Text('Donate PKR ${_amount.toStringAsFixed(0)}'),
                ),
              ],
            ),
          ),
          if (_isProcessingPayment)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}