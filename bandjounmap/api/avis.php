<?php
require_once 'config/connexion.php';

// Récupérer les avis d'une cité
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        if (isset($_GET['cite_id'])) {
            $stmt = $pdo->prepare(
                "SELECT * FROM avis 
                 WHERE cite_id = ? AND statut = 'approuve' 
                 ORDER BY created_at DESC"
            );
            $stmt->execute([$_GET['cite_id']]);
            echo json_encode($stmt->fetchAll());
        }
    } catch (PDOException $e) {
        echo json_encode(['error' => $e->getMessage()]);
    }
}

// Soumettre un avis
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $stmt = $pdo->prepare(
            "INSERT INTO avis 
             (cite_id, satisfaction, commentaire, statut) 
             VALUES (?, ?, ?, 'en_attente')"
        );
        $stmt->execute([
            $data['cite_id'],
            $data['satisfaction'],
            $data['commentaire']
        ]);
        echo json_encode(['success' => true]);
    } catch (PDOException $e) {
        echo json_encode(['error' => $e->getMessage()]);
    }
}
?>