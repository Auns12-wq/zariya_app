import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/charity.dart';
import '../widgets/charity_card.dart';
import '../utils/theme.dart';
import 'login_screen.dart';
import 'charity_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Charity>> _charitiesFuture;
  final ApiService _api = ApiService();
  int? _userId;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _loadUserAndData();
  }

  Future<void> _loadUserAndData() async {
    final id = await AuthService.getUserId();
    if (mounted) {
      setState(() {
        _userId = id;
        _isLoggedIn = id != null;
      });
      _refreshData();
    }
  }

  void _refreshData() {
    setState(() {
      if (_isLoggedIn && _userId != null) {
        _charitiesFuture = _api.getRecommendations(_userId!);
      } else {
        _charitiesFuture = _api.getGeneralNGOs();
      }
    });
  }

  void _onDonatePressed(Charity charity) {
    if (!_isLoggedIn) {
      _showLoginRequiredDialog();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CharityDetailScreen(
            charity: charity,
            userId: _userId!,
            onDonateSuccess: _refreshData,
          ),
        ),
      );
    }
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registration Required'),
        content: const Text('Please register or login first to donate.'),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
            ),
            child: const Text('Register / Login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
      body: FutureBuilder<List<Charity>>(
        future: _charitiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final charities = snapshot.data!;
          if (charities.isEmpty) {
            // ✅ Updated message as requested
            return const Center(child: Text('No NGOs available. Please try again later.'));
          }
          return ListView.builder(
            itemCount: charities.length,
            itemBuilder: (context, index) {
              final c = charities[index];
              return CharityCard(
                charity: c,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CharityDetailScreen(
                        charity: c,
                        userId: _userId,
                        onDonateSuccess: _refreshData,
                      ),
                    ),
                  );
                },
                onDonateTap: () => _onDonatePressed(c),
              );
            },
          );
        },
      ),
    );
  }
}