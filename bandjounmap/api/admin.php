<?php
require_once 'config/connexion.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $action = $data['action'] ?? '';

        // Connexion admin
        if ($action === 'login') {
            $stmt = $pdo->prepare(
                "SELECT * FROM admin 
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
                    'message' => 'Connexion réussie'
                ]);
            } else {
                http_response_code(401);
                echo json_encode([
                    'success' => false,
                    'message' => 'Identifiants incorrects'
                ]);
            }
        }

        // Valider ou rejeter une soumission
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

        // Valider un avis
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

        // Supprimer une cité
        elseif ($action === 'supprimer_cite') {
            $stmt = $pdo->prepare(
                "DELETE FROM cites WHERE id = ?"
            );
            $stmt->execute([$data['id']]);
            echo json_encode(['success' => true]);
        }

        // Modifier le statut d'une cité
        elseif ($action === 'modifier_statut') {
            $stmt = $pdo->prepare(
                "UPDATE cites 
                 SET statut = ? 
                 WHERE id = ?"
            );
            $stmt->execute([
                $data['statut'],
                $data['id']
            ]);
            echo json_encode(['success' => true]);
        }

    } catch (PDOException $e) {
        echo json_encode(['error' => $e->getMessage()]);
    }
}
?>