import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quartier.dart';
import '../models/cite.dart';
import '../models/avis.dart';

class ApiService {
  // URL de base de l'API PHP
  static const String baseUrl = 'http://localhost/bandjounmap/api';

  // ===== QUARTIERS =====
  static Future<List<Quartier>> getQuartiers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/quartiers.php'),
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => Quartier.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // ===== CITÉS =====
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

  static Future<Cite?> getCiteDetail(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cites.php?id=$id'),
      );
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
  static Future<List<Avis>> getAvis(int citeId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/avis.php?cite_id=$citeId'),
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => Avis.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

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
}