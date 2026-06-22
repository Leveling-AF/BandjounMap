<?php
/**
 * API pour la gestion des quartiers de l'application BandjounMap.
 *
 * Fonctionnalités :
 * 1. GET : Récupère la liste de tous les quartiers (triés par vedette puis nom).
 * 2. POST (ajouter) : Crée un nouveau quartier avec son image.
 * 3. POST (modifier) : Met à jour les informations d'un quartier existant, y compris l'image.
 * 4. POST (supprimer) : Supprime un quartier par son identifiant.
 */

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'config/connexion.php';

// --- RÉCUPÉRATION (GET) ---
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        $sql = "SELECT * FROM quartiers ORDER BY est_vedette DESC, nom ASC";
        $stmt = $pdo->prepare($sql);
        $stmt->execute();
        $quartiers = $stmt->fetchAll();
        echo json_encode($quartiers);
    } catch (PDOException $e) {
        http_response_code(500);
        echo json_encode(['error' => $e->getMessage()]);
    }
}

// --- ACTIONS ADMINISTRATEUR (POST) ---
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $action = $data['action'] ?? '';

        // AJOUTER UN QUARTIER
        if ($action === 'ajouter') {
            $stmt = $pdo->prepare("INSERT INTO quartiers (nom, zone, description, image_url, verifie, est_vedette) VALUES (?, ?, ?, ?, 1, ?)");
            $stmt->execute([
                $data['nom'],
                $data['zone'],
                $data['description'],
                $data['image_url'] ?? '',
                $data['est_vedette'] ? 1 : 0
            ]);
            echo json_encode(['success' => true]);
        }

        // MODIFIER UN QUARTIER (Prise en compte du champ image_url)
        elseif ($action === 'modifier') {
            $stmt = $pdo->prepare("UPDATE quartiers SET nom = ?, zone = ?, description = ?, image_url = ?, est_vedette = ? WHERE id = ?");
            $stmt->execute([
                $data['nom'],
                $data['zone'],
                $data['description'],
                $data['image_url'] ?? '',
                $data['est_vedette'] ? 1 : 0,
                $data['id']
            ]);
            echo json_encode(['success' => true]);
        }

        // SUPPRIMER UN QUARTIER
        elseif ($action === 'supprimer') {
            $stmt = $pdo->prepare("DELETE FROM quartiers WHERE id = ?");
            $stmt->execute([$data['id']]);
            echo json_encode(['success' => true]);
        }

    } catch (PDOException $e) {
        http_response_code(500);
        echo json_encode(['error' => $e->getMessage()]);
    }
}
?>
