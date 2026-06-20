import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_colors.dart';
import '../../models/cite.dart';
import '../../models/avis.dart';
import '../../services/api_service.dart';

class CiteDetailScreen extends StatefulWidget {
  final Cite cite;
  const CiteDetailScreen({super.key, required this.cite});

  @override
  State<CiteDetailScreen> createState() => _CiteDetailScreenState();
}

class _CiteDetailScreenState extends State<CiteDetailScreen> {
  List<Avis> _avis = [];
  bool _loadingAvis = true;

  @override
  void initState() {
    super.initState();
    _chargerAvis();
  }

  Future<void> _chargerAvis() async {
    final data = await ApiService.getAvis(widget.cite.id);
    setState(() {
      _avis = data;
      _loadingAvis = false;
    });
  }

  Future<void> _ouvrirWhatsApp() async {
    final numero = widget.cite.proprietaireWhatsapp;
    if (numero.isEmpty) return;
    final url = Uri.parse(
      'https://wa.me/$numero?text=Bonjour, je suis intéressé par la cité ${widget.cite.nom}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _appeler() async {
    final tel = widget.cite.proprietaireTel;
    if (tel.isEmpty) return;
    final url = Uri.parse('tel:$tel');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _afficherFormulaireAvis() {
    String satisfaction = 'satisfait';
    final commentaireController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Laisser un avis',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Votre satisfaction :'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(
                              () => satisfaction = 'satisfait'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: satisfaction == 'satisfait'
                              ? AppColors.available
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: satisfaction == 'satisfait'
                                ? AppColors.available
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.thumb_up,
                              color: satisfaction == 'satisfait'
                                  ? Colors.white
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Satisfait',
                              style: TextStyle(
                                color: satisfaction == 'satisfait'
                                    ? Colors.white
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(
                              () => satisfaction = 'pas_satisfait'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: satisfaction == 'pas_satisfait'
                              ? AppColors.unavailable
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: satisfaction == 'pas_satisfait'
                                ? AppColors.unavailable
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.thumb_down,
                              color: satisfaction == 'pas_satisfait'
                                  ? Colors.white
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Pas satisfait',
                              style: TextStyle(
                                color: satisfaction == 'pas_satisfait'
                                    ? Colors.white
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: commentaireController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Votre commentaire (optionnel)...',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final ok = await ApiService.soumettrAvis(
                      citeId: widget.cite.id,
                      satisfaction: satisfaction,
                      commentaire: commentaireController.text,
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok
                              ? 'Avis soumis avec succès !'
                              : 'Erreur lors de la soumission'),
                          backgroundColor:
                          ok ? AppColors.available : AppColors.unavailable,
                        ),
                      );
                    }
                  },
                  child: const Text('Soumettre mon avis'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cite = widget.cite;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.primaryLight,
                child: const Center(
                  child: Icon(
                    Icons.apartment,
                    size: 100,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom + statut
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cite.nom,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: cite.disponible
                              ? AppColors.available
                              : AppColors.unavailable,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          cite.disponible ? 'Disponible' : 'Indisponible',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Prix
                  Text(
                    cite.prixMin == 0
                        ? 'Prix non renseigné'
                        : '${cite.prixMin} FCFA / mois',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Infos
                  _infoRow(Icons.person, 'Propriétaire',
                      cite.proprietaireNom.isEmpty
                          ? 'Non renseigné'
                          : cite.proprietaireNom),
                  _infoRow(Icons.directions_walk, 'Distance IUT',
                      cite.distanceIut.isEmpty
                          ? 'Non renseignée'
                          : cite.distanceIut),
                  _infoRow(Icons.bed, 'Type de chambre', cite.typeChambre),
                  _infoRow(Icons.chair, 'Meublé',
                      cite.meuble ? 'Oui' : 'Non'),
                  const SizedBox(height: 16),

                  // Description
                  if (cite.description.isNotEmpty) ...[
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cite.description,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Boutons contact
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _appeler,
                          icon: const Icon(Icons.phone),
                          label: const Text('Appeler'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                                color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _ouvrirWhatsApp,
                          icon: const Icon(Icons.message),
                          label: const Text('WhatsApp'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section avis
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Avis des étudiants',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: _afficherFormulaireAvis,
                        child: const Text('+ Laisser un avis'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  _loadingAvis
                      ? const CircularProgressIndicator()
                      : _avis.isEmpty
                      ? const Text(
                    'Aucun avis pour le moment.',
                    style: TextStyle(color: Colors.grey),
                  )
                      : Column(
                    children: _avis
                        .map((a) => _AvisCard(avis: a))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(
            '$label : ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}

class _AvisCard extends StatelessWidget {
  final Avis avis;
  const _AvisCard({required this.avis});

  @override
  Widget build(BuildContext context) {
    final satisfait = avis.satisfaction == 'satisfait';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: satisfait
            ? Colors.green.shade50
            : Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: satisfait
              ? Colors.green.shade200
              : Colors.red.shade200,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            satisfait ? Icons.thumb_up : Icons.thumb_down,
            color: satisfait ? AppColors.available : AppColors.unavailable,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  satisfait ? 'Satisfait' : 'Pas satisfait',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: satisfait
                        ? AppColors.available
                        : AppColors.unavailable,
                  ),
                ),
                if (avis.commentaire.isNotEmpty)
                  Text(
                    avis.commentaire,
                    style: const TextStyle(color: Colors.grey),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}