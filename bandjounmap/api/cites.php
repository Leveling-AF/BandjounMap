<?php
require_once 'config/connexion.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        // Detail d'une cite
        if (isset($_GET['id'])) {
            $stmt = $pdo->prepare("SELECT * FROM cites WHERE id = ?");
            $stmt->execute([$_GET['id']]);
            $cite = $stmt->fetch();

            // Récupérer les images
            $stmtImg = $pdo->prepare(
                "SELECT url FROM images_cites 
                 WHERE cite_id = ? ORDER BY ordre ASC"
            );
            $stmtImg->execute([$_GET['id']]);
            $images = $stmtImg->fetchAll(PDO::FETCH_COLUMN);
            $cite['images'] = $images;

            echo json_encode($cite);

        // Liste des cites par quartier
        } elseif (isset($_GET['quartier_id'])) {
            $stmt = $pdo->prepare(
                "SELECT * FROM cites 
                 WHERE quartier_id = ? AND statut = 'publie' 
                 ORDER BY disponible DESC, nom ASC"
            );
            $stmt->execute([$_GET['quartier_id']]);
            $cites = $stmt->fetchAll();

            // Ajouter les images pour chaque cite
            foreach ($cites as &$cite) {
                $stmtImg = $pdo->prepare(
                    "SELECT url FROM images_cites 
                     WHERE cite_id = ? ORDER BY ordre ASC LIMIT 1"
                );
                $stmtImg->execute([$cite['id']]);
                $cite['images'] = $stmtImg->fetchAll(PDO::FETCH_COLUMN);
            }

            echo json_encode($cites);

        // Toutes les cites
        } else {
            $stmt = $pdo->prepare(
                "SELECT * FROM cites WHERE statut = 'publie'"
            );
            $stmt->execute();
            echo json_encode($stmt->fetchAll());
        }
    } catch (PDOException $e) {
        echo json_encode(['error' => $e->getMessage()]);
    }
}
?>