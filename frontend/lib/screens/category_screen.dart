import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/charity.dart';
import '../widgets/charity_card.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../services/auth_service.dart';
import '../widgets/gradient_scaffold.dart'; // Import GradientScaffold
import 'login_screen.dart';
import 'charity_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

// FadeInWidget can be removed if already in gradient_scaffold; but we keep here for safety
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

class _CategoryScreenState extends State<CategoryScreen> {
  final ApiService _api = ApiService();
  String _selectedCategory = 'education';
  List<Charity> _charities = [];
  bool _loading = false;
  int? _userId;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final id = await AuthService.getUserId();
    setState(() {
      _userId = id;
      _isLoggedIn = id != null;
    });
    _fetchNGOs();
  }

  Future<void> _fetchNGOs() async {
    setState(() => _loading = true);
    try {
      final list = await _api.getNGOsByCategory(_selectedCategory);
      if (mounted) setState(() => _charities = list);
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

  void _onDonatePressed(Charity charity) {
    if (!_isLoggedIn) {
      _showLoginDialog();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CharityDetailScreen(
            charity: charity,
            userId: _userId!,
            onDonateSuccess: () {},
          ),
        ),
      );
    }
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text('Please login to donate.'),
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

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/images/logo.png', width: 50, height: 50),
        ),
        title: const Text('Categories'),
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.black,
      ),
      body: FadeInWidget(
        child: Column(
          children: [
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: Constants.mainCategories.length,
                itemBuilder: (context, index) {
                  final cat = Constants.mainCategories[index];
                  final isSelected = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilterChip(
                      label: Row(
                        children: [
                          Text(Constants.categoryIcons[cat] ?? ''),
                          const SizedBox(width: 6),
                          Text(cat.toUpperCase()),
                        ],
                      ),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => _selectedCategory = cat);
                        _fetchNGOs();
                      },
                      backgroundColor: AppTheme.white,
                      selectedColor: AppTheme.primaryGreen.withOpacity(0.2),
                      checkmarkColor: AppTheme.primaryGreen,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _charities.length,
                      itemBuilder: (context, index) {
                        final c = _charities[index];
                        return CharityCard(
                          charity: c,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CharityDetailScreen(
                                charity: c,
                                userId: _userId,
                                onDonateSuccess: () {},
                              ),
                            ),
                          ),
                          onDonateTap: () => _onDonatePressed(c),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}