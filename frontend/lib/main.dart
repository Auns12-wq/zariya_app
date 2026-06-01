import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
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
import 'widgets/connectivity_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Stripe.publishableKey = 'pk_test_51TczXiH83UTQphjbIlpbxz52r1iKmFCTJuLUyOOvA5HV3Ko3HPWN8MHz5VuGEQAnpgvXJ1CH7AO3wRriOZEIsZKl001zGnJ7Cj';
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
      // ✅ ConnectivityWrapper INSIDE builder (avoids Directionality error)
      builder: (context, child) {
        return ConnectivityWrapper(
          child: child!,
        );
      },
    );
  }
}

// ✅ MainNavigator with animated bottom navigation icons
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _animationController;
  late List<Animation<double>> _scaleAnimations;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimations = List.generate(5, (index) =>
      Tween<double>(begin: 1.0, end: 1.2).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
      ),
    );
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

  void _onTap(int index) {
    _animationController.forward().then((_) {
      _animationController.reverse();
      setState(() {
        _selectedIndex = index;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final refreshTrigger = Provider.of<DonationProvider>(context).refreshTrigger;
    _screens[0] = HomeScreen(key: ValueKey(refreshTrigger));

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTap,      // ✅ animated tap handler
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: List.generate(5, (index) {
          final icons = [Icons.home, Icons.category, Icons.history, Icons.search, Icons.person];
          final labels = ['Home', 'Category', 'History', 'Search', 'Profile'];
          return BottomNavigationBarItem(
            icon: ScaleTransition(
              scale: _scaleAnimations[index],
              child: Icon(icons[index]),
            ),
            label: labels[index],
          );
        }),
      ),
    );
  }
}