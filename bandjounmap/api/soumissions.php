<?php
require_once 'config/connexion.php';

// Récupérer les soumissions (admin)
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        $statut = $_GET['statut'] ?? 'en_attente';
        $stmt = $pdo->prepare(
            "SELECT * FROM soumissions 
             WHERE statut = ? 
             ORDER BY created_at DESC"
        );
        $stmt->execute([$statut]);
        echo json_encode($stmt->fetchAll());
    } catch (PDOException $e) {
        echo json_encode(['error' => $e->getMessage()]);
    }
}

// Soumettre une nouvelle cité
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $stmt = $pdo->prepare(
            "INSERT INTO soumissions 
             (type, nom, zone, prix, contact_whatsapp, description) 
             VALUES (?, ?, ?, ?, ?, ?)"
        );
        $stmt->execute([
            $data['type'],
            $data['nom'],
            $data['zone'],
            $data['prix'],
            $data['contact_whatsapp'],
            $data['description']
        ]);
        echo json_encode(['success' => true]);
    } catch (PDOException $e) {
        echo json_encode(['error' => $e->getMessage()]);
    }
}
?>