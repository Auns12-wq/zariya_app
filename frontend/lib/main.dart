import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';        // ✅ added for Stripe
import 'package:provider/provider.dart';
import 'providers/donation_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/category_screen.dart';
import 'screens/history_screen.dart';
import 'screens/search_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/login_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();              // ✅ required for Stripe
  // Replace with your actual Stripe publishable key (test mode)
  Stripe.publishableKey = 'pk_test_51TczXiH83UTQphjbIlpbxz52r1iKmFCTJuLUyOOvA5HV3Ko3HPWN8MHz5VuGEQAnpgvXJ1CH7AO3wRriOZEIsZKl001zGnJ7Cj'; // ✅ add your key here
  runApp(
    ChangeNotifierProvider(
      create: (_) => DonationProvider(),
      child: const ZariyaApp(),
    ),
  );
}

class ZariyaApp extends StatelessWidget {
  const ZariyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ذریعہ',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const MainNavigator(),
        '/admin': (context) => const AdminDashboard(),
        '/login': (context) => const LoginScreen(),
      },
      onGenerateRoute: (settings) {
        return PageRouteBuilder(
          settings: settings,
          pageBuilder: (_, __, ___) => const MainNavigator(),
          transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
          transitionDuration: const Duration(milliseconds: 300),
        );
      },
      builder: (context, child) {
        ErrorWidget.builder = (FlutterErrorDetails details) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Something went wrong:\n${details.exceptionAsString()}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                    child: const Text('Restart'),
                  ),
                ],
              ),
            ),
          );
        };
        return child!;
      },
    );
  }
}

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _buildScreens();
  }

  void _buildScreens() {
    _screens = [
      HomeScreen(
          key: ValueKey(
              Provider.of<DonationProvider>(context, listen: false).refreshTrigger)),
      const CategoryScreen(),
      const HistoryScreen(),
      const SearchScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final refreshTrigger = Provider.of<DonationProvider>(context).refreshTrigger;
    _screens[0] = HomeScreen(key: ValueKey(refreshTrigger));

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Category'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}