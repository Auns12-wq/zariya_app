import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/theme.dart';
import '../providers/donation_provider.dart';
import '../widgets/gradient_scaffold.dart'; // provides GradientScaffold & FadeInWidget
import 'login_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _donations = [];
  bool _loading = true;
  int? _userId;

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Provider.of<DonationProvider>(context, listen: true).addListener(() {
      _loadHistory();
    });
  }

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final id = await AuthService.getUserId();
    if (id == null) {
      if (mounted) setState(() => _loading = false);
    } else {
      _userId = id;
      await _loadHistory();
    }
  }

  Future<void> _loadHistory() async {
    if (mounted) setState(() => _loading = true);
    try {
      final data = await _api.getDonationHistory(_userId!);
      if (mounted) setState(() => _donations = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appBar = AppBar(
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Image.asset('assets/images/logo.png', width: 50, height: 50),
      ),
      title: const Text('Donation History'),
      backgroundColor: AppTheme.white,
      foregroundColor: AppTheme.black,
    );

    // Not logged in
    if (_userId == null && !_loading) {
      return GradientScaffold(
        appBar: appBar,
        body: FadeInWidget(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('Please login to view your donation history'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                  ),
                  child: const Text('Login'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Loading
    if (_loading) {
      return GradientScaffold(
        appBar: appBar,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Empty list
    if (_donations.isEmpty) {
      return GradientScaffold(
        appBar: appBar,
        body: const Center(child: Text('No donations yet. Start giving!')),
      );
    }

    final format = NumberFormat.currency(symbol: 'PKR ', decimalDigits: 0);

    // Donation list
    return GradientScaffold(
      appBar: appBar,
      body: FadeInWidget(
        child: ListView.builder(
          itemCount: _donations.length,
          itemBuilder: (context, index) {
            final d = _donations[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: Text(d['image_emoji'] ?? '❤️', style: const TextStyle(fontSize: 28)),
                title: Text(d['charity_name']),
                subtitle: Text(
                  '${d['category']} • ${DateFormat.yMMMd().format(DateTime.parse(d['donation_date']))} • Payment: ${d['payment_method'] ?? 'stripe'}',
                ),
                trailing: Text(
                  format.format(_toDouble(d['amount'])),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}