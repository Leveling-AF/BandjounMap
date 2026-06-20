class Avis {
  final int id;
  final int citeId;
  final String satisfaction;
  final String commentaire;
  final String statut;
  final String createdAt;

  Avis({
    required this.id,
    required this.citeId,
    required this.satisfaction,
    required this.commentaire,
    required this.statut,
    required this.createdAt,
  });

  factory Avis.fromJson(Map<String, dynamic> json) {
    return Avis(
      id: int.parse(json['id'].toString()),
      citeId: int.parse(json['cite_id'].toString()),
      satisfaction: json['satisfaction'] ?? '',
      commentaire: json['commentaire'] ?? '',
      statut: json['statut'] ?? 'en_attente',
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cite_id': citeId,
      'satisfaction': satisfaction,
      'commentaire': commentaire,
      'statut': statut,
      'created_at': createdAt,
    };
  }
}