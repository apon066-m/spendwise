import 'package:flutter/material.dart';
import '../../core/app_routes.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'transactions_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _titles = ['Dashboard', 'Transactions', 'Settings'];

  static const _pages = [
    DashboardScreen(),
    TransactionsScreen(),
    SettingsScreen(),
  ];

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Wide screens (tablet, phone landscape, browser) use a side rail
        final wide = constraints.maxWidth >= 720;
        final body = IndexedStack(index: _index, children: _pages);

        return Scaffold(
          appBar: AppBar(title: Text(_titles[_index])),
          body: wide
              ? Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _select,
                labelType: NavigationRailLabelType.all,
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    selectedIcon: Icon(Icons.dashboard),
                    label: Text('Dashboard'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.list_alt_outlined),
                    selectedIcon: Icon(Icons.list_alt),
                    label: Text('Transactions'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.settings_outlined),
                    selectedIcon: Icon(Icons.settings),
                    label: Text('Settings'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          )
              : body,
          floatingActionButton: _index == 2
              ? null
              : FloatingActionButton.extended(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.addExpense),
            tooltip: 'Add a new expense',
            icon: const Icon(Icons.add),
            label: const Text('Add expense'),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
                tooltip: 'Dashboard tab',
              ),
              NavigationDestination(
                icon: Icon(Icons.list_alt_outlined),
                selectedIcon: Icon(Icons.list_alt),
                label: 'Transactions',
                tooltip: 'Transactions tab',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Settings',
                tooltip: 'Settings tab',
              ),
            ],
          ),
        );
      },
    );
  }
}