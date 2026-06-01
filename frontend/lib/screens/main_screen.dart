import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'category_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

// Fade‑in widget for screen content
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

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;

  // Animation controller for the icon scale effect
  late AnimationController _animationController;
  late List<Animation<double>> _scaleAnimations;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    CategoryScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    // Create an animation for each bottom nav item (scale from 1.0 to 1.2)
    _scaleAnimations = List.generate(5, (index) =>
      Tween<double>(begin: 1.0, end: 1.2).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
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
  Widget build(BuildContext context) {
    return Scaffold(
      // Wrap each screen content with FadeInWidget to animate when it appears
      body: FadeInWidget(
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTap,   // Use animated tap handler
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: List.generate(5, (index) {
          // Define the icons and labels
          final icons = [Icons.home, Icons.search, Icons.category, Icons.history, Icons.person];
          final labels = ['Home', 'Search', 'Categories', 'History', 'Profile'];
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