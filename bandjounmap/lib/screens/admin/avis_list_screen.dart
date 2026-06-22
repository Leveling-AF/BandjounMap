import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../services/api_service.dart';

/// Écran permettant à l'administrateur de modérer les avis des étudiants.
class AvisListScreen extends StatefulWidget {
  const AvisListScreen({super.key});

  @override
  State<AvisListScreen> createState() => _AvisListScreenState();
}

class _AvisListScreenState extends State<AvisListScreen> {
  List<dynamic> _avis = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _chargerAvis();
  }

  /// Récupère tous les avis (en attente ou non) pour la modération.
  Future<void> _chargerAvis() async {
    setState(() => _loading = true);
    // Note: On utilise une action spécifique pour l'admin
    try {
      final response = await ApiService.getAdminStats(); // On pourrait créer getAdminAvis
      // Pour l'instant, on simule ou on utilise une méthode générique
      setState(() {
        _avis = []; // À connecter avec une vraie méthode API
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modération des avis', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _avis.isEmpty
              ? const Center(child: Text('Aucun avis à modérer pour le moment.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _avis.length,
                  itemBuilder: (context, index) {
                    final item = _avis[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(item['commentaire'] ?? ''),
                        subtitle: Text('Satisfaction: ${item['satisfaction']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () {}),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () {}),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
