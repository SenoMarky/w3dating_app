import 'package:flutter/material.dart';
import 'package:w3dating_app/template/bottom_navigation.dart';
import 'package:w3dating_app/home/home_screen.dart';
import 'package:w3dating_app/explore/explore_screen.dart';
import 'package:w3dating_app/wishlist/wishlist_screen.dart';
import 'package:w3dating_app/chat/chat_list_new_api.dart';
import 'package:w3dating_app/profile/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ExploreScreen(),
    const WishlistScreen(),
    const ChatListPage(),
    const ProfileScreen(),
  ];

  void _onNavChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _BottomNavWrapper(
        currentIndex: _currentIndex,
        onChanged: _onNavChanged,
      ),
    );
  }
}

class _BottomNavWrapper extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onChanged;

  const _BottomNavWrapper({
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black54
                : Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(context, Icons.home_outlined, 0),
          _navItem(context, Icons.search, 1),
          _navItem(context, Icons.favorite_outline, 2),
          _navItem(context, Icons.chat_bubble_outline, 3),
          _navItem(context, Icons.person_outline, 4),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, IconData icon, int index) {
    final isActive = index == currentIndex;
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => onChanged(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isActive ? scheme.primary : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 28,
          color: isActive
              ? Colors.white
              : Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.black87,
        ),
      ),
    );
  }
}
