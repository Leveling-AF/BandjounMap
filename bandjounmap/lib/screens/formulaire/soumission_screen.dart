import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_colors.dart';
import '../../services/api_service.dart';

/// Écran permettant aux propriétaires de soumettre une nouvelle cité.
/// Ce formulaire recueille les informations nécessaires pour la validation par l'admin.
class SoumissionScreen extends StatefulWidget {
  const SoumissionScreen({super.key});

  @override
  State<SoumissionScreen> createState() => _SoumissionScreenState();
}

class _SoumissionScreenState extends State<SoumissionScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Contrôleurs pour les champs de saisie
  final _nomController = TextEditingController();
  final _zoneController = TextEditingController();
  final _prixController = TextEditingController();
  final _contactController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  bool _loading = false;

  /// Envoie les données au serveur via l'ApiService.
  Future<void> _envoyerSoumission() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final success = await ApiService.soumettreNouveleCite(
      nom: _nomController.text,
      zone: _zoneController.text,
      prix: int.parse(_prixController.text),
      contact: _contactController.text,
      description: _descriptionController.text,
    );

    setState(() => _loading = false);

    if (success && mounted) {
      _showSuccessDialog();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de l\'envoi. Vérifiez votre connexion.'),
          backgroundColor: AppColors.unavailable,
        ),
      );
    }
  }

  /// Affiche un message de succès après une soumission réussie.
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Soumission réussie !'),
        content: const Text(
          'Votre cité a été envoyée pour validation. Elle sera visible après approbation par l\'administrateur.'
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Ferme le dialogue
              Navigator.pop(context); // Retourne à l'écran précédent
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _zoneController.dispose();
    _prixController.dispose();
    _contactController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soumettre une cité'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Proposez votre logement 🏠',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Remplissez ce formulaire pour faire connaître votre cité aux étudiants.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // Nom de la cité
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: 'Nom de la cité',
                  hintText: 'Ex: Cité de l\'Avenir',
                  prefixIcon: Icon(Icons.business, color: AppColors.primary),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),

              // Zone / Quartier
              TextFormField(
                controller: _zoneController,
                decoration: const InputDecoration(
                  labelText: 'Zone / Quartier',
                  hintText: 'Ex: Kouog (près de l\'IUT)',
                  prefixIcon: Icon(Icons.location_on, color: AppColors.primary),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),

              // Prix
              TextFormField(
                controller: _prixController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Prix estimé (par mois)',
                  hintText: 'Ex: 15000',
                  suffixText: 'FCFA',
                  prefixIcon: Icon(Icons.money, color: AppColors.primary),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Champ requis';
                  if (int.tryParse(v) == null) return 'Entrez un nombre valide';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Contact WhatsApp
              TextFormField(
                controller: _contactController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Contact WhatsApp (Propriétaire)',
                  hintText: 'Ex: 6XXXXXXXX',
                  prefixIcon: Icon(Icons.chat, color: AppColors.primary),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Champ requis';
                  if (v.length < 9) return 'Le numéro doit avoir au moins 9 chiffres';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description des chambres',
                  hintText: 'Ex: Chambres de 20m², douches internes, électricité prépayée...',
                  alignLabelWithHint: true,
                ),
                validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 32),

              // Bouton d'envoi
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _envoyerSoumission,
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Envoyer pour validation'),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Note: Votre annonce sera vérifiée manuellement par notre équipe avant d\'être publiée.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
