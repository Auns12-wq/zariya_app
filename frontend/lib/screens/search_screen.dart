import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/charity.dart';
import '../widgets/charity_card.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'charity_detail_screen.dart';
import '../utils/theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _searchController = TextEditingController();
  List<Charity> _results = [];
  List<String> _suggestions = [];
  bool _loading = false;
  int? _userId;
  bool _isLoggedIn = false;
  Timer? _debounce;

  // Minimum characters before showing suggestions
  static const int _minSuggestLength = 2;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUserId() async {
    final id = await AuthService.getUserId();
    if (mounted) {
      setState(() {
        _userId = id;
        _isLoggedIn = id != null;
      });
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    // Only start debounce if query meets minimum length
    if (query.length >= _minSuggestLength) {
      _debounce = Timer(const Duration(milliseconds: 500), () {
        _fetchSuggestions(query);
      });
    } else {
      // Clear suggestions when query is too short
      if (mounted) setState(() => _suggestions = []);
    }
  }

  Future<void> _fetchSuggestions(String query) async {
    // Double-check length (safety)
    if (query.length < _minSuggestLength) {
      if (mounted) setState(() => _suggestions = []);
      return;
    }
    try {
      final all = await _api.searchNGOs(query);
      if (mounted) {
        setState(() {
          // Limit to 10 suggestions
          _suggestions = all.map((c) => c.name).take(10).toList();
        });
      }
    } catch (e) {
      // ignore errors for suggestions
    }
  }

  Future<void> _search({String? forcedQuery}) async {
    final query = forcedQuery ?? _searchController.text.trim();
    if (query.isEmpty) return;
    if (mounted) setState(() => _loading = true);
    try {
      final list = await _api.searchNGOs(query);
      if (mounted) {
        setState(() {
          _results = list;
          _suggestions = [];
        });
      }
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
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/images/logo.png', width: 50, height: 50),
        ),
        title: const Text('Search NGOs'),
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.black,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchAnchor(
              builder: (BuildContext context, SearchController controller) {
                return SearchBar(
                  controller: _searchController,
                  hintText: 'Search by name, location...',
                  onChanged: _onSearchChanged,
                  onSubmitted: (_) => _search(),
                  leading: const Icon(Icons.search),
                  trailing: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _suggestions = [];
                          _results = [];
                        });
                      },
                    ),
                  ],
                );
              },
              suggestionsBuilder: (BuildContext context, SearchController controller) {
                return _suggestions.map((name) {
                  return ListTile(
                    title: Text(name),
                    onTap: () {
                      _searchController.text = name;
                      controller.closeView('');
                      _search(forcedQuery: name);
                    },
                  );
                }).toList();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final c = _results[index];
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
    );
  }
}