<?php
require_once 'db.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false]);
    exit;
}

$input    = json_decode(file_get_contents('php://input'), true);
$type     = $input['type']     ?? 'Manual SOS';
$location = $input['location'] ?? 'Unknown';

$db   = getDB();
$stmt = $db->prepare(
    "INSERT INTO reports (type, severity, description, location, status, created_at)
     VALUES (?, 'high', 'SOS auto-triggered by Guardian Mode', ?, 'active', NOW())"
);
$stmt->bind_param('ss', $type, $location);

if ($stmt->execute()) {
    echo json_encode(['success' => true, 'id' => $db->insert_id]);
} else {
    echo json_encode(['success' => false, 'message' => $db->error]);
}

$stmt->close();
$db->close();
?>
