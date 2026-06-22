import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../models/cite.dart';
import '../../services/api_service.dart';
import '../cite/cite_detail_screen.dart';

class KouogScreen extends StatefulWidget {
  const KouogScreen({super.key});

  @override
  State<KouogScreen> createState() => _KouogScreenState();
}

class _KouogScreenState extends State<KouogScreen> {
  List<Cite> _cites = [];
  List<Cite> _filtres = [];
  bool _loading = true;
  String _filtreActif = 'Tous';

  final List<String> _filtreOptions = [
    'Tous',
    'Disponible',
    'Moins de 10k',
    'Meublé',
  ];

  @override
  void initState() {
    super.initState();
    _chargerCites();
  }

  Future<void> _chargerCites() async {
    final data = await ApiService.getCites(quartierId: 1);
    setState(() {
      _cites = data;
      _filtres = data;
      _loading = false;
    });
  }

  void _appliquerFiltre(String filtre) {
    setState(() {
      _filtreActif = filtre;
      switch (filtre) {
        case 'Disponible':
          _filtres = _cites.where((c) => c.disponible).toList();
          break;
        case 'Moins de 10k':
          _filtres = _cites.where((c) => c.prixMin < 10000).toList();
          break;
        case 'Meublé':
          _filtres = _cites.where((c) => c.meuble).toList();
          break;
        default:
          _filtres = _cites;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header vert Kouog
          SliverAppBar(
            expandedHeight: 250, // Augmenté de 220 à 250 pour éviter l'overflow
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView( // Ajout d'un scroll au cas où pour l'en-tête
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 40),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '📍 QUARTIER KOUOG',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '🎓 Zone IUT-FV',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Colline de Kih · Bandjoun',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                          const Text(
                            'Trouvez votre logement étudiant ici',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              _chip('🏛️ IUT Fotso Victor'),
                              _chip('⛰️ Colline Kih'),
                              _chip('🏠 ${_cites.where((c) => c.disponible).length} cités dispo'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _statCard(
                    '${_cites.where((c) => c.disponible).length}',
                    'Cités disponibles',
                  ),
                  const SizedBox(width: 12),
                  _statCard(
                    _cites.isEmpty
                        ? '-'
                        : '${_cites.map((c) => c.prixMin).reduce((a, b) => a < b ? a : b) ~/ 1000}k',
                    'Prix min / mois',
                  ),
                  const SizedBox(width: 12),
                  _statCard('~5mn', 'Distance IUT'),
                ],
              ),
            ),
          ),

          // Filtres
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filtreOptions.length,
                itemBuilder: (context, index) {
                  final filtre = _filtreOptions[index];
                  final actif = _filtreActif == filtre;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _appliquerFiltre(filtre),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: actif
                              ? AppColors.primary
                              : Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: actif
                                ? AppColors.primary
                                : AppColors.divider,
                          ),
                        ),
                        child: Text(
                          filtre,
                          style: TextStyle(
                            color: actif
                                ? Colors.white
                                : AppColors.darkText,
                            fontWeight: actif
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Titre liste
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '🏠 Logements disponibles',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Liste des cités
          _loading
              ? const SliverToBoxAdapter(
            child: Center(child: CircularProgressIndicator()),
          )
              : _filtres.isEmpty
              ? const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Text(
                  'Aucune cité trouvée',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          )
              : SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  return _CiteCard(cite: _filtres[index]);
                },
                childCount: _filtres.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }

  Widget _statCard(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CiteCard extends StatelessWidget {
  final Cite cite;
  const _CiteCard({required this.cite});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CiteDetailScreen(cite: cite),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image placeholder
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.apartment,
                color: AppColors.primary,
                size: 35,
              ),
            ),
            const SizedBox(width: 14),
            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cite.nom,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.person,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        'Propriétaire : ${cite.proprietaireNom.isEmpty ? "N/A" : cite.proprietaireNom}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (cite.distanceIut.isNotEmpty)
                        _badge(
                          '🚶 ${cite.distanceIut}',
                          Colors.grey.shade100,
                          Colors.black87,
                        ),
                      const SizedBox(width: 6),
                      _badge(
                        '🛏️ Chambre ${cite.typeChambre}',
                        Colors.blue.shade50,
                        Colors.blue.shade700,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _badge(
                    cite.disponible ? '✅ Disponible' : '❌ Indisponible',
                    cite.disponible
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    cite.disponible
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: textColor),
      ),
    );
  }
}
