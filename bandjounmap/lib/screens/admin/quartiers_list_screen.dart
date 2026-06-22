import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/app_colors.dart';
import '../../models/quartier.dart';
import '../../services/api_service.dart';

/// Écran de gestion des quartiers pour l'administrateur.
/// 
/// Gère la recherche, l'ajout, la modification (avec image) et la suppression.
class QuartiersListScreen extends StatefulWidget {
  const QuartiersListScreen({super.key});

  @override
  State<QuartiersListScreen> createState() => _QuartiersListScreenState();
}

class _QuartiersListScreenState extends State<QuartiersListScreen> {
  List<Quartier> _quartiers = [];
  List<Quartier> _filtres = [];
  bool _loading = true;
  bool _isSearching = false;
  bool _isUploading = false;
  
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _chargerQuartiers();
  }

  /// Charge les quartiers et met à jour l'interface.
  Future<void> _chargerQuartiers() async {
    setState(() => _loading = true);
    final data = await ApiService.getQuartiers();
    if (!mounted) return;
    setState(() {
      _quartiers = data;
      _filtres = data;
      _loading = false;
    });
  }

  /// Filtre les quartiers selon la recherche.
  void _filtrerQuartiers(String query) {
    setState(() {
      _filtres = _quartiers
          .where((q) =>
              q.nom.toLowerCase().contains(query.toLowerCase()) ||
              q.zone.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  /// Supprime un quartier.
  Future<void> _supprimerQuartier(int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce quartier ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (ok != true) return;
    
    final success = await ApiService.supprimerQuartier(id);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quartier supprimé')));
      _chargerQuartiers();
    }
  }

  /// Sélectionne une image et l'upload.
  Future<void> _choisirEtUploaderImage(TextEditingController controller, StateSetter setModalState) async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.gallery);
    
    if (file != null) {
      setModalState(() => _isUploading = true);
      final bytes = await file.readAsBytes();
      final url = await ApiService.uploadImage(bytes, file.name);
      
      if (!mounted) return;
      
      if (url != null) {
        controller.text = url;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Image uploadée !')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Échec de l\'upload'), backgroundColor: Colors.red));
      }
      setModalState(() => _isUploading = false);
    }
  }

  /// Formulaire d'ajout ou de modification.
  void _ouvrirFormulaire({Quartier? quartier}) {
    final bool isEdit = quartier != null;
    final nomController = TextEditingController(text: quartier?.nom);
    final zoneController = TextEditingController(text: quartier?.zone);
    final descController = TextEditingController(text: quartier?.description);
    final imgController = TextEditingController(text: quartier?.imageUrl);
    bool estVedette = quartier?.estVedette ?? false;
    _isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isEdit ? 'Modifier le Quartier' : 'Nouveau Quartier', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(controller: nomController, decoration: const InputDecoration(labelText: 'Nom du quartier')),
                const SizedBox(height: 12),
                TextField(controller: zoneController, decoration: const InputDecoration(labelText: 'Zone (ex: Kouog)')),
                const SizedBox(height: 12),
                TextField(
                  controller: imgController, 
                  decoration: InputDecoration(
                    labelText: 'URL de l\'image',
                    suffixIcon: _isUploading 
                      ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                      : IconButton(
                          icon: const Icon(Icons.add_a_photo_outlined, color: AppColors.primary),
                          onPressed: () => _choisirEtUploaderImage(imgController, setModalState),
                        ),
                  )
                ),
                const SizedBox(height: 12),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Mettre en vedette (⭐)'),
                  value: estVedette,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setModalState(() => estVedette = v),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nomController.text.isEmpty) return;
                      bool success;
                      if (isEdit) {
                        success = await ApiService.modifierQuartier(
                          id: quartier.id,
                          nom: nomController.text,
                          zone: zoneController.text,
                          description: descController.text,
                          imageUrl: imgController.text,
                          estVedette: estVedette,
                        );
                      } else {
                        success = await ApiService.ajouterQuartier(
                          nom: nomController.text,
                          zone: zoneController.text,
                          description: descController.text,
                          imageUrl: imgController.text,
                          estVedette: estVedette,
                        );
                      }

                      if (!mounted) return;

                      if (success) {
                        Navigator.pop(context);
                        _chargerQuartiers();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEdit ? 'Mise à jour réussie' : 'Quartier créé')));
                      }
                    },
                    child: Text(isEdit ? 'Mettre à Jour' : 'Enregistrer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? Container(
                height: 40,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: const TextStyle(color: Colors.black), // Texte en noir
                  decoration: const InputDecoration(
                    hintText: ' Rechercher...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(bottom: 10, left: 10),
                  ),
                  onChanged: _filtrerQuartiers,
                ),
              )
            : const Text('Gestion des Quartiers', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                  _filtrerQuartiers('');
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filtres.length,
              itemBuilder: (context, index) {
                final q = _filtres[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: q.estVedette ? AppColors.accent : AppColors.primaryLight,
                      child: Text(q.nom[0], style: TextStyle(color: q.estVedette ? Colors.white : AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(q.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(q.zone),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blue), onPressed: () => _ouvrirFormulaire(quartier: q)),
                        IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _supprimerQuartier(q.id)),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _ouvrirFormulaire(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
