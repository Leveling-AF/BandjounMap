<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'config/connexion.php';

// Gestion des requêtes GET (pour les statistiques)
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (isset($_GET['action']) && $_GET['action'] === 'stats') {
        try {
            $stats = [];

            // Compte les quartiers enregistrés
            $stats['quartiers'] = $pdo->query("SELECT COUNT(*) FROM quartiers")->fetchColumn();

            // Compte les cités officiellement publiées
            $stats['cites'] = $pdo->query("SELECT COUNT(*) FROM cites WHERE statut = 'publie'")->fetchColumn();

            // Compte les nouvelles soumissions de propriétaires en attente de validation
            $stats['soumissions'] = $pdo->query("SELECT COUNT(*) FROM soumissions WHERE statut = 'en_attente'")->fetchColumn();

            // Compte les avis/commentaires d'étudiants en attente de modération
            $stats['avis'] = $pdo->query("SELECT COUNT(*) FROM avis WHERE statut = 'en_attente'")->fetchColumn();

            echo json_encode($stats);
        } catch (PDOException $e) {
            http_response_code(500);
            echo json_encode(['error' => $e->getMessage()]);
        }
        exit;
    }
}

// Gestion des requêtes POST (Connexion et Actions d'administration)
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $action = $data['action'] ?? '';

        // Authentification Administrateur
        if ($action === 'login') {
            // On vérifie le username et le mot de passe (haché en SHA256 pour correspondre à la DB)
            $stmt = $pdo->prepare(
                "SELECT id, username FROM admin
                 WHERE username = ? 
                 AND password_hash = SHA2(?, 256)"
            );
            $stmt->execute([
                $data['username'],
                $data['password']
            ]);
            $admin = $stmt->fetch();

            if ($admin) {
                echo json_encode([
                    'success' => true,
                    'message' => 'Connexion réussie',
                    'user' => $admin
                ]);
            } else {
                http_response_code(401);
                echo json_encode([
                    'success' => false,
                    'message' => 'Identifiants incorrects'
                ]);
            }
        }

        // Valider ou rejeter une soumission de cité
        elseif ($action === 'valider') {
            $stmt = $pdo->prepare(
                "UPDATE soumissions 
                 SET statut = ? 
                 WHERE id = ?"
            );
            $stmt->execute([
                $data['statut'],
                $data['id']
            ]);
            echo json_encode(['success' => true]);
        }

        // Modérer un avis (publier ou rejeter)
        elseif ($action === 'valider_avis') {
            $stmt = $pdo->prepare(
                "UPDATE avis 
                 SET statut = ? 
                 WHERE id = ?"
            );
            $stmt->execute([
                $data['statut'],
                $data['id']
            ]);
            echo json_encode(['success' => true]);
        }

        // Supprimer une cité de la base
        elseif ($action === 'supprimer_cite') {
            $stmt = $pdo->prepare(
                "DELETE FROM cites WHERE id = ?"
            );
            $stmt->execute([$data['id']]);
            echo json_encode(['success' => true]);
        }

    } catch (PDOException $e) {
        http_response_code(500);
        echo json_encode(['error' => $e->getMessage()]);
    }
}
?>