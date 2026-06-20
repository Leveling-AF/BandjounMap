<?php
require_once 'config/connexion.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    try {
        $sql = "SELECT * FROM quartiers ORDER BY est_vedette DESC, nom ASC";
        $stmt = $pdo->prepare($sql);
        $stmt->execute();
        $quartiers = $stmt->fetchAll();
        echo json_encode($quartiers);
    } catch (PDOException $e) {
        echo json_encode(['error' => $e->getMessage()]);
    }
}
?>