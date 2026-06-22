import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quartier.dart';
import '../models/cite.dart';
import '../models/avis.dart';

/// Service centralisant tous les appels à l'API PHP.
class ApiService {
  // URL de base de l'API PHP hébergée sur WAMP.
  static const String baseUrl = 'http://localhost/bandjounmap/api';

  // ===== QUARTIERS =====

  /// Récupère la liste de tous les quartiers.
  static Future<List<Quartier>> getQuartiers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/quartiers.php'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => Quartier.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Ajoute un nouveau quartier avec une image optionnelle.
  static Future<bool> ajouterQuartier({
    required String nom,
    required String zone,
    required String description,
    String imageUrl = '',
    bool estVedette = false,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/quartiers.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'ajouter',
          'nom': nom,
          'zone': zone,
          'description': description,
          'image_url': imageUrl,
          'verifie': true,
          'est_vedette': estVedette,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Modifie un quartier existant, incluant son image.
  static Future<bool> modifierQuartier({
    required int id,
    required String nom,
    required String zone,
    required String description,
    String imageUrl = '',
    required bool estVedette,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/quartiers.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'modifier',
          'id': id,
          'nom': nom,
          'zone': zone,
          'description': description,
          'image_url': imageUrl,
          'verifie': true,
          'est_vedette': estVedette,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Supprime un quartier par son ID.
  static Future<bool> supprimerQuartier(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/quartiers.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'supprimer',
          'id': id,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Upload une image vers le serveur et retourne son URL.
  static Future<String?> uploadImage(List<int> bytes, String filename) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload.php'));
      request.files.add(http.MultipartFile.fromBytes('image', bytes, filename: filename));
      
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['url'];
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ===== CITÉS =====

  /// Récupère la liste des cités, optionnellement filtrée par quartier.
  static Future<List<Cite>> getCites({int? quartierId}) async {
    try {
      String url = '$baseUrl/cites.php';
      if (quartierId != null) {
        url += '?quartier_id=$quartierId';
      }
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => Cite.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // ... (le reste du fichier reste inchangé)

  /// Récupère les détails d'une cité spécifique.
  static Future<Cite?> getCiteDetail(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/cites.php?id=$id'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Cite.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ===== AVIS =====

  /// Récupère les avis pour une cité donnée.
  static Future<List<Avis>> getAvis(int citeId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/avis.php?cite_id=$citeId'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => Avis.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Envoie un nouvel avis pour une cité.
  static Future<bool> soumettrAvis({
    required int citeId,
    required String satisfaction,
    required String commentaire,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/avis.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'cite_id': citeId,
          'satisfaction': satisfaction,
          'commentaire': commentaire,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ===== SOUMISSION CITÉ =====

  /// Permet à un propriétaire de soumettre une nouvelle cité pour validation.
  static Future<bool> soumettreNouveleCite({
    required String nom,
    required String zone,
    required int prix,
    required String contact,
    required String description,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/soumissions.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'type': 'cite',
          'nom': nom,
          'zone': zone,
          'prix': prix,
          'contact_whatsapp': contact,
          'description': description,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ===== ADMIN =====

  /// Tente de connecter l'administrateur.
  static Future<bool> loginAdmin({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/admin.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'login',
          'username': username,
          'password': password,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Récupère la liste des soumissions en attente.
  static Future<List<Map<String, dynamic>>> getSoumissions() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/soumissions.php'));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Valide ou rejette une soumission.
  static Future<bool> validerSoumission(int id, String statut) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/admin.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'action': 'valider',
          'id': id,
          'statut': statut,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Récupère les statistiques globales pour le dashboard Admin.
  static Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/admin.php?action=stats'));
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(json.decode(response.body));
      }
      return {};
    } catch (e) {
      return {};
    }
  }
}
