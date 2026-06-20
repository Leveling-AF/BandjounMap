// Test de widget pour l'application BandjounMap.
// Ce fichier contient des tests pour vérifier le bon chargement de l'interface
// utilisateur et la navigation de l'application
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bandjounmap/main.dart';

void main() {
  /// Test de fumée pour la navigation.
  /// Vérifie que l'application démarre correctement et affiche les onglets de navigation.
  testWidgets('Navigation smoke test', (WidgetTester tester) async {
    // Construit notre application et déclenche un rafraîchissement.
    await tester.pumpWidget(const BandjounMapApp());

    // Vérifie que les éléments de la barre de navigation sont présents.
    // L'application commence par défaut sur l'onglet 'Accueil'.
    expect(find.text('Accueil'), findsWidgets);
    expect(find.text('IUT-FV'), findsOneWidget);
    expect(find.text('Favoris'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);

    // Simule un clic sur l'onglet 'IUT-FV'.
    await tester.tap(find.text('IUT-FV'));
    await tester.pump();

    // Vérifie que nous sommes toujours dans l'application après le changement d'onglet.
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });
}
