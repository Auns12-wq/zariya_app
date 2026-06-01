import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/charity.dart';
import '../widgets/charity_card.dart';
import '../services/auth_service.dart';
import '../utils/theme.dart';
import '../widgets/gradient_scaffold.dart'; // provides GradientScaffold & FadeInWidget
import 'login_screen.dart';
import 'charity_detail_screen.dart';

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

  @override
  void initState() {
    super.initState();
    _loadUserId();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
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

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    if (query.length >= 2) {
      _fetchSuggestions(query);
    } else {
      if (mounted) setState(() => _suggestions = []);
    }
  }

  Future<void> _fetchSuggestions(String query) async {
    try {
      final results = await _api.searchNGOs(query);
      final uniqueNames = results.map((c) => c.name).toSet().toList();
      if (mounted) {
        setState(() => _suggestions = uniqueNames);
      }
    } catch (e) {
      debugPrint('Error fetching suggestions: $e');
    }
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    if (mounted) setState(() => _loading = true);
    try {
      final list = await _api.searchNGOs(query);
      if (mounted) setState(() => _results = list);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSuggestionTap(String suggestion) {
    _searchController.text = suggestion;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: suggestion.length),
    );
    setState(() => _suggestions = []);
    _search();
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
            userId: _userId,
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
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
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
        title: const Text('Search NGOs'),
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.black,
      ),
      body: FadeInWidget(
        child: Column(
          children: [
            // Search bar with suggestions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by name...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _results = [];
                                  _suggestions = [];
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                  // Suggestions dropdown
                  if (_suggestions.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _suggestions.length > 5 ? 5 : _suggestions.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            leading: const Icon(Icons.search, size: 18),
                            title: Text(_suggestions[index]),
                            onTap: () => _onSuggestionTap(_suggestions[index]),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            // Search results
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _results.isEmpty && _searchController.text.isNotEmpty
                      ? const Center(child: Text('No NGOs found.'))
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
      ),
    );
  }
}