<?php
/**
 * API d'upload d'images - BandjounMap
 *
 * Reçoit une image via une requête Multipart (POST), l'enregistre dans le dossier 'uploads/'
 * et retourne l'URL publique de l'image.
 */

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

require_once 'config/connexion.php';

$upload_dir = 'uploads/';

// Créer le dossier s'il nt'existe pas
if (!is_dir($upload_dir)) {
    mkdir($upload_dir, 0777, true);
}

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_FILES['image'])) {
    $file = $_FILES['image'];
    $ext = pathinfo($file['name'], PATHINFO_EXTENSION);

    // Générer un nom unique pour éviter les doublons
    $new_name = 'img_' . uniqid() . '.' . $ext;
    $target_path = $upload_dir . $new_name;

    if (move_uploaded_file($file['tmp_name'], $target_path)) {
        // Retourner l'URL complète
        // Note: Ajustez 'http://localhost/bandjounmap/api/' si votre URL est différente
        $base_url = "http://localhost/bandjounmap/api/";
        echo json_encode([
            'success' => true,
            'url' => $base_url . $target_path
        ]);
    } else {
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'message' => "Erreur lors de l'enregistrement du fichier."
        ]);
    }
} else {
    http_response_code(400);
    echo json_encode([
        'success' => false,
        'message' => "Aucune image reçue."
    ]);
}
?>
