import 'dart:ui';
import 'package:flutter/material.dart';
import 'home_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';

class NavRoot extends StatefulWidget {
  const NavRoot({super.key});

  @override
  State<NavRoot> createState() => _NavRootState();
}

class _NavRootState extends State<NavRoot> {
  int index = 0;

  final pages = const [HomePage(), CartPage(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBody: true,

      body: IndexedStack(index: index, children: pages),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(bottom: 8),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.55),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withValues(alpha: 0.12),
                    blurRadius: 25,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),

              child: NavigationBarTheme(
                data: NavigationBarThemeData(
                  labelTextStyle: WidgetStatePropertyAll(
                    TextStyle(
                      fontFamily: "NotoSans",
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                child: NavigationBar(
                  height: 80,
                  backgroundColor: Colors.transparent,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  selectedIndex: index,
                  indicatorColor: theme.colorScheme.primary.withValues(
                    alpha: 0.18,
                  ),
                  animationDuration: const Duration(milliseconds: 350),

                  onDestinationSelected: (value) {
                    setState(() => index = value);
                  },

                  destinations: [
                    _navItem(
                      emoji: "🏡",
                      selected: index == 0,
                      label: "Home",
                      theme: theme,
                    ),
                    _navItem(
                      emoji: "🛍️",
                      selected: index == 1,
                      label: "Shop",
                      theme: theme,
                    ),
                    _navItem(
                      emoji: "👤",
                      selected: index == 2,
                      label: "Profile",
                      theme: theme,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  NavigationDestination _navItem({
    required String emoji,
    required bool selected,
    required String label,
    required ThemeData theme,
  }) {
    return NavigationDestination(
      label: label,
      icon: AnimatedScale(
        scale: selected ? 1.22 : 1.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: selected ? 1.0 : 0.55,
          child: Text(
            emoji,
            style: TextStyle(
              fontSize: selected ? 30 : 26,
              fontFamily: "NotoColorEmoji",
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
      ),
      selectedIcon: Text(
        emoji,
        style: TextStyle(
          fontSize: 30,
          fontFamily: "NotoColorEmoji",
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
