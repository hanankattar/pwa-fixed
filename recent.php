<?php
require_once 'db.php';

$db    = getDB();
$limit = (int)($_GET['limit'] ?? 5);

$stmt = $db->prepare(
    "SELECT type, severity, location, created_at
     FROM reports
     ORDER BY created_at DESC
     LIMIT ?"
);
$stmt->bind_param('i', $limit);
$stmt->execute();

$result = $stmt->get_result();
$items  = [];

while ($row = $result->fetch_assoc()) {
    $items[] = $row;
}

echo json_encode($items);
$stmt->close();
$db->close();
?>
