class Cite {
  final int id;
  final int quartierId;
  final String nom;
  final String description;
  final int prixMin;
  final int prixMax;
  final String distanceIut;
  final String typeChambre;
  final bool meuble;
  final bool disponible;
  final String proprietaireNom;
  final String proprietaireWhatsapp;
  final String proprietaireTel;
  final String statut;
  final List<String> images;

  Cite({
    required this.id,
    required this.quartierId,
    required this.nom,
    required this.description,
    required this.prixMin,
    required this.prixMax,
    required this.distanceIut,
    required this.typeChambre,
    required this.meuble,
    required this.disponible,
    required this.proprietaireNom,
    required this.proprietaireWhatsapp,
    required this.proprietaireTel,
    required this.statut,
    required this.images,
  });

  factory Cite.fromJson(Map<String, dynamic> json) {
    return Cite(
      id: int.parse(json['id'].toString()),
      quartierId: int.parse(json['quartier_id'].toString()),
      nom: json['nom'] ?? '',
      description: json['description'] ?? '',
      prixMin: int.parse(json['prix_min']?.toString() ?? '0'),
      prixMax: int.parse(json['prix_max']?.toString() ?? '0'),
      distanceIut: json['distance_iut'] ?? '',
      typeChambre: json['type_chambre'] ?? 'simple',
      meuble: json['meuble'] == '1' || json['meuble'] == true,
      disponible: json['disponible'] == '1' || json['disponible'] == true,
      proprietaireNom: json['proprietaire_nom'] ?? '',
      proprietaireWhatsapp: json['proprietaire_whatsapp'] ?? '',
      proprietaireTel: json['proprietaire_tel'] ?? '',
      statut: json['statut'] ?? 'en_attente',
      images: json['images'] != null
          ? List<String>.from(json['images'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quartier_id': quartierId,
      'nom': nom,
      'description': description,
      'prix_min': prixMin,
      'prix_max': prixMax,
      'distance_iut': distanceIut,
      'type_chambre': typeChambre,
      'meuble': meuble,
      'disponible': disponible,
      'proprietaire_nom': proprietaireNom,
      'proprietaire_whatsapp': proprietaireWhatsapp,
      'proprietaire_tel': proprietaireTel,
      'statut': statut,
      'images': images,
    };
  }
}