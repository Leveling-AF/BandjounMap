import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../services/api_service.dart';
import 'soumissions_list_screen.dart';
import 'quartiers_list_screen.dart';

/// Écran d'administration de l'application BandjounMap.
/// 
/// Permet de visualiser les statistiques de la base de données en temps réel
/// et de gérer les nouvelles soumissions des propriétaires ainsi que les quartiers.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool _connecte = false;
  bool _loading = false;

  /// Stockage des statistiques. Initialisé avec '0' pour un affichage propre au départ.
  final Map<String, String> _stats = {
    'soumissions': '0',
    'avis': '0',
    'cites': '0',
    'quartiers': '0',
  };

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  /// Récupère les chiffres depuis l'API PHP.
  /// En cas d'erreur SQL côté serveur, une SnackBar s'affiche avec le détail.
  Future<void> _chargerStats() async {
    try {
      final data = await ApiService.getAdminStats();
      
      if (data.containsKey('error') && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur SQL : ${data['error']}')),
        );
        return;
      }

      if (data.isNotEmpty) {
        setState(() {
          data.forEach((key, value) {
            _stats[key] = value.toString();
          });
        });
      }
    } catch (e) {
      debugPrint("Erreur connexion API : $e");
    }
  }

  /// Procède à la connexion et charge les données immédiatement après.
  Future<void> _seConnecter() async {
    setState(() => _loading = true);
    try {
      final ok = await ApiService.loginAdmin(
        username: _usernameController.text,
        password: _passwordController.text,
      );
      
      if (ok) {
        await _chargerStats();
        setState(() {
          _connecte = true;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Identifiants incorrects'),
              backgroundColor: AppColors.unavailable,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _loading = false);
      debugPrint("Erreur lors de la connexion : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('⚙️ Administration', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primary,
        actions: _connecte
            ? [
                IconButton(
                  tooltip: 'Actualiser',
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: _chargerStats,
                ),
                IconButton(
                  tooltip: 'Déconnexion',
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () => setState(() => _connecte = false),
                )
              ]
            : null,
      ),
      body: _connecte ? _dashboardAdmin() : _formulaireConnexion(),
    );
  }

  /// Formulaire de connexion simplifié.
  Widget _formulaireConnexion() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.admin_panel_settings, size: 80, color: AppColors.primary),
          const SizedBox(height: 20),
          const Text('Accès Administrateur', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: 'Utilisateur', prefixIcon: Icon(Icons.person)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe', prefixIcon: Icon(Icons.lock)),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _seConnecter,
              child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Se connecter'),
            ),
          ),
        ],
      ),
    );
  }

  /// Tableau de bord dynamique.
  Widget _dashboardAdmin() {
    return RefreshIndicator(
      onRefresh: _chargerStats,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Bannière de bienvenue
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bienvenue 👋', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Données en temps réel de BandjounMap', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Statistiques globales', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          // Grille de cartes de statistiques
          Row(
            children: [
              _statCard(
                Icons.pending_actions, 
                'Soumissions', 
                _stats['soumissions'] ?? '0', 
                AppColors.pending,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SoumissionsListScreen()),
                  );
                  _chargerStats();
                },
              ),
              const SizedBox(width: 12),
              _statCard(Icons.rate_review, 'Avis reçus', _stats['avis'] ?? '0', AppColors.primary),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statCard(Icons.apartment, 'Cités en ligne', _stats['cites'] ?? '0', AppColors.available),
              const SizedBox(width: 12),
              _statCard(
                Icons.location_city, 
                'Quartiers', 
                _stats['quartiers'] ?? '0', 
                AppColors.accent,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const QuartiersListScreen()),
                  );
                  _chargerStats();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget de carte de statistique cliquable.
  Widget _statCard(IconData icon, String label, String value, Color color, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
                    Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
