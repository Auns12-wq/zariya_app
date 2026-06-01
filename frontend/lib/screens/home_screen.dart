import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/charity.dart';
import '../widgets/charity_card.dart';
import '../utils/theme.dart';
import '../widgets/gradient_scaffold.dart';
import 'login_screen.dart';
import 'charity_detail_screen.dart';

class ShimmerLoadingCards extends StatelessWidget {
  const ShimmerLoadingCards({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Card(
          margin: const EdgeInsets.all(12),
          child: Container(height: 180),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  final ApiService _api = ApiService();
  int? _userId;
  bool _isLoggedIn = false;
  
  // Cache data to prevent refetching on every build
  List<Charity>? _cachedCharities;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isInitialLoad = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadUserAndData();
  }

  Future<void> _loadUserAndData() async {
    final id = await AuthService.getUserId();
    if (!mounted) return;
    
    setState(() {
      _userId = id;
      _isLoggedIn = id != null;
    });
    await _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      List<Charity> charities;
      if (_isLoggedIn && _userId != null) {
        charities = await _api.getRecommendations(_userId!);
      } else {
        charities = await _api.getGeneralNGOs();
      }
      
      if (mounted) {
        setState(() {
          _cachedCharities = charities;
          _isLoading = false;
          _isInitialLoad = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
          _isInitialLoad = false;
        });
      }
    }
  }

  void _refreshData() {
    _loadData();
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
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return GradientScaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/images/logo.png', width: 50, height: 50),
        ),
        title: const Text('ذریعہ'),
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.black,
      ),
      body: FadeInWidget(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    // Show shimmer only on first load
    if (_isInitialLoad && _isLoading) {
      return const ShimmerLoadingCards();
    }
    
    // Show error with retry button
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: $_errorMessage'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _refreshData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    
    // Show cached data or empty message
    final charities = _cachedCharities;
    if (charities == null || charities.isEmpty) {
      return const Center(child: Text('No NGOs available. Please try again later.'));
    }
    
    return ListView.builder(
      itemCount: charities.length,
      itemBuilder: (context, index) {
        final charity = charities[index];
        return CharityCard(
          charity: charity,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CharityDetailScreen(
                  charity: charity,
                  userId: _userId,
                  onDonateSuccess: _refreshData,
                ),
              ),
            );
          },
          onDonateTap: () => _onDonatePressed(charity),
        );
      },
    );
  }
}