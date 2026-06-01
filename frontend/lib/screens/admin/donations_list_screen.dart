import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/gradient_scaffold.dart';

// Define the FadeInWidget locally (or import if you have it elsewhere)
class FadeInWidget extends StatelessWidget {
  final Widget child;
  const FadeInWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      builder: (_, value, __) => Opacity(opacity: value, child: child),
    );
  }
}

class DonationsListScreen extends StatefulWidget {
  const DonationsListScreen({super.key});

  @override
  State<DonationsListScreen> createState() => _DonationsListScreenState();
}

class _DonationsListScreenState extends State<DonationsListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _donations = [];
  bool _loading = true;
  String? _error;

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  @override
  void initState() {
    super.initState();
    _loadDonations();
  }

  Future<void> _loadDonations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.getAllDonationsAdmin();
      if (mounted) setState(() => _donations = data);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(symbol: 'PKR ', decimalDigits: 0);

    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: $_error'),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadDonations, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_donations.isEmpty) return const Center(child: Text('No donations yet.'));

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('All Donations'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: FadeInWidget(
        child: RefreshIndicator(
          onRefresh: _loadDonations,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 16,
                columns: const [
                  DataColumn(label: Text('User')),
                  DataColumn(label: Text('NGO')),
                  DataColumn(label: Text('Amount')),
                  DataColumn(label: Text('Payment Method')),
                  DataColumn(label: Text('Date')),
                ],
                rows: _donations.map((d) {
                  return DataRow(cells: [
                    DataCell(Text(d['user_name'] ?? 'Anonymous')),
                    DataCell(Text(d['charity_name'])),
                    DataCell(Text(format.format(_toDouble(d['amount'])))),
                    DataCell(Text(d['payment_method'] ?? 'stripe')),
                    DataCell(Text(DateFormat.yMMMd().add_jm().format(DateTime.parse(d['donation_date'])))),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}