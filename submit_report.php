<?php
require_once 'db.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'message' => 'POST only']);
    exit;
}

$type        = $_POST['type']        ?? '';
$severity    = $_POST['severity']    ?? 'medium';
$description = $_POST['description'] ?? '';
$location    = $_POST['location']    ?? '';

if (!$type || !$description || !$location) {
    echo json_encode(['success' => false, 'message' => 'Missing required fields']);
    exit;
}

$db = getDB();

// Handle evidence upload
$evidence_path = null;
if (isset($_FILES['evidence']) && $_FILES['evidence']['error'] === UPLOAD_ERR_OK) {
    $upload_dir = '../uploads/';
    if (!is_dir($upload_dir)) mkdir($upload_dir, 0755, true);

    $ext      = pathinfo($_FILES['evidence']['name'], PATHINFO_EXTENSION);
    $filename = uniqid('ev_') . '.' . $ext;
    $dest     = $upload_dir . $filename;

    if (move_uploaded_file($_FILES['evidence']['tmp_name'], $dest)) {
        $evidence_path = 'uploads/' . $filename;
    }
}

$stmt = $db->prepare(
    "INSERT INTO reports (type, severity, description, location, evidence_path, status, created_at)
     VALUES (?, ?, ?, ?, ?, 'active', NOW())"
);
$stmt->bind_param('sssss', $type, $severity, $description, $location, $evidence_path);

if ($stmt->execute()) {
    echo json_encode(['success' => true, 'id' => $db->insert_id]);
} else {
    echo json_encode(['success' => false, 'message' => $db->error]);
}

$stmt->close();
$db->close();
?>
