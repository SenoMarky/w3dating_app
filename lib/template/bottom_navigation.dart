import 'package:flutter/material.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onIndexChanged;

  const AppBottomNavigation({
    Key? key,
    this.currentIndex = 0,
    this.onIndexChanged,
  }) : super(key: key);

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
      child: Stack(
        children: [
          // Animated blob background
          AnimatedPositioned(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
            left: _getPositionX(currentIndex),
            top: 6,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Navigation items
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(context, Icons.home_outlined, 0),
              _navItem(context, Icons.search, 1),
              _navItem(context, Icons.favorite_outline, 2),
              _navItem(context, Icons.chat_bubble_outline, 3),
              _navItem(context, Icons.person_outline, 4),
            ],
          ),
        ],
      ),
    );
  }

  double _getPositionX(int index) {
    final baseWidth = 56.0;
    final spacing = 24.0 + baseWidth / 5;
    return (index * spacing) + 12;
  }

  Widget _navItem(BuildContext context, IconData icon, int index) {
    final isActive = index == currentIndex;

    return GestureDetector(
      onTap: () => onIndexChanged?.call(index),
      child: SizedBox(
        width: 56,
        height: 56,
        child: Center(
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
      ),
    );
  }
}
