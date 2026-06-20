import 'package:flutter/material.dart';
import 'config/app_theme.dart';
import 'screens/home/home_screen.dart';
import 'screens/kouog/kouog_screen.dart';
import 'screens/favoris/favoris_screen.dart';
import 'screens/admin/admin_screen.dart';

/// Point d'entrée principal de l'application BandjounMap.
void main() {
  runApp(const BandjounMapApp());
}

/// Classe racine de l'application.
/// Configure le thème via [AppTheme] et définit l'écran de navigation principal.
class BandjounMapApp extends StatelessWidget {
  const BandjounMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BandjounMap',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainNavigation(),
    );
  }
}

/// Widget gérant la navigation principale via une barre de navigation inférieure.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  /// Index de l'onglet actuellement sélectionné.
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    /// Liste des écrans correspondant aux onglets de navigation.
    final List<Widget> screens = [
      const HomeScreen(),
      const KouogScreen(),
      const FavorisScreen(),
      const AdminScreen(),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'IUT-FV',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            activeIcon: Icon(Icons.favorite),
            label: 'Favoris',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings_outlined),
            activeIcon: Icon(Icons.admin_panel_settings),
            label: 'Admin',
          ),
        ],
      ),
    );
  }
}
