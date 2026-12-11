import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:harvest_haven_mobile/core/widgets/bottom_nav_bar.dart';

/// Holds the 4 tabs: Home, Target, Message, Setting (in this order).
/// IndexedStack keeps each tab alive, so switching tabs doesn't reload them.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.pages, this.initialIndex = 0});

  final List<Widget> pages;
  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  @override
  void initState() {
    super.initState();
    assert(widget.pages.length == 4, 'MainShell needs exactly 4 pages');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: widget.pages),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

/// go_router shell wrapping [StatefulNavigationShell] so sub-screens pushed
/// within each branch preserve the 4-tab [AppBottomNavBar].
class RouterShell extends StatelessWidget {
  const RouterShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
