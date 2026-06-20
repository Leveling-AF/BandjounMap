import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Classe utilitaire centralisant la configuration du thème de l'application.
///
/// L'utilisation d'une classe dédiée permet de maintenir une cohérence visuelle
/// et facilite la mise à jour des styles (boutons, champs de saisie, etc.)
/// à travers toute l'application BandjounMap.
class AppTheme {

  /// Génère la configuration du thème clair (Light Theme).
  ///
  /// Ce thème s'appuie sur [Material 3] et utilise la palette de couleurs
  /// définie dans [AppColors], inspirée de l'identité visuelle de l'IUT-FV.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,

      /// Configuration du schéma de couleurs principal.
      /// [seedColor] génère automatiquement des nuances harmonieuses.
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.white,
      ),

      /// Style personnalisé pour la barre de navigation du bas.
      /// Définit l'élévation, les couleurs d'icônes et le comportement des labels.
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.greyText,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),

      /// Style par défaut de tous les boutons de type [ElevatedButton].
      /// Inclut les arrondis (12px), les marges internes et le style du texte.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),

      /// Apparence globale des composants [Card].
      /// Définit l'ombre portée (elevation) et les coins arrondis (16px).
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      /// Configuration esthétique des formulaires et champs de texte.
      /// Gère le remplissage, les bordures par défaut et les bordures lors du focus.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        labelStyle: const TextStyle(color: AppColors.greyText),
      ),

      /// Style de la barre d'outils supérieure (AppBar).
      /// Utilise la couleur primaire et centre le titre par défaut.
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}