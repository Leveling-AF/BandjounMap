import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../services/api_service.dart';

/// Écran affichant la liste des soumissions de cités en attente de validation.
class SoumissionsListScreen extends StatefulWidget {
  const SoumissionsListScreen({super.key});

  @override
  State<SoumissionsListScreen> createState() => _SoumissionsListScreenState();
}

class _SoumissionsListScreenState extends State<SoumissionsListScreen> {
  List<Map<String, dynamic>> _soumissions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _chargerSoumissions();
  }

  /// Récupère la liste des soumissions "en attente" depuis l'API.
  Future<void> _chargerSoumissions() async {
    setState(() => _loading = true);
    final data = await ApiService.getSoumissions();
    setState(() {
      _soumissions = data;
      _loading = false;
    });
  }

  /// Valide ou rejette une soumission.
  /// [id] : l'identifiant de la soumission.
  /// [statut] : 'approuve' ou 'rejete'.
  Future<void> _gererSoumission(int id, String statut) async {
    final success = await ApiService.validerSoumission(id, statut);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(statut == 'approuve' ? 'Soumission validée !' : 'Soumission rejetée'),
          backgroundColor: statut == 'approuve' ? AppColors.available : AppColors.unavailable,
        ),
      );
      _chargerSoumissions(); // Rafraîchit la liste
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soumissions en attente', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _soumissions.isEmpty
              ? const Center(child: Text('Aucune soumission en attente'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _soumissions.length,
                  itemBuilder: (context, index) {
                    final s = _soumissions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  s['nom'] ?? 'Sans nom',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.pending.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text('En attente', style: TextStyle(color: AppColors.pending, fontSize: 12)),
                                ),
                              ],
                            ),
                            const Divider(height: 24),
                            _infoRow(Icons.location_on, 'Zone', s['zone']),
                            _infoRow(Icons.money, 'Prix', '${s['prix']} FCFA/mois'),
                            _infoRow(Icons.phone, 'Contact', s['contact_whatsapp']),
                            const SizedBox(height: 12),
                            const Text('Description :', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text(s['description'] ?? 'Pas de description', style: const TextStyle(color: Colors.grey)),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _gererSoumission(int.parse(s['id'].toString()), 'rejete'),
                                    icon: const Icon(Icons.close, color: Colors.red),
                                    label: const Text('Rejeter', style: TextStyle(color: Colors.red)),
                                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _gererSoumission(int.parse(s['id'].toString()), 'approuve'),
                                    icon: const Icon(Icons.check),
                                    label: const Text('Valider'),
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.available),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _infoRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text('$label : ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value?.toString() ?? 'N/A'),
        ],
      ),
    );
  }
}
