class Quartier {
  final int id;
  final String nom;
  final String zone;
  final String description;
  final String imageUrl;
  final bool verifie;
  final bool estVedette;

  Quartier({
    required this.id,
    required this.nom,
    required this.zone,
    required this.description,
    required this.imageUrl,
    required this.verifie,
    required this.estVedette,
  });

  factory Quartier.fromJson(Map<String, dynamic> json) {
    return Quartier(
      id: int.parse(json['id'].toString()),
      nom: json['nom'] ?? '',
      zone: json['zone'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      verifie: json['verifie'].toString() == '1',
      estVedette: json['est_vedette'].toString() == '1',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'zone': zone,
      'description': description,
      'image_url': imageUrl,
      'verifie': verifie,
      'est_vedette': estVedette,
    };
  }
}