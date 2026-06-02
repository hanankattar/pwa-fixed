<?php
require_once 'db.php';

$db     = getDB();
$filter = $_GET['filter'] ?? 'all';

$sql = "SELECT id, type, severity, description, location, status, created_at
        FROM reports";

if ($filter === 'sos') {
    $sql .= " WHERE type = 'SOS'";
} elseif ($filter === 'resolved') {
    $sql .= " WHERE status = 'resolved'";
} elseif ($filter !== 'all') {
    $f    = $db->real_escape_string($filter);
    $sql .= " WHERE LOWER(type) LIKE '%$f%'";
}

$sql .= " ORDER BY created_at DESC LIMIT 20";

$result = $db->query($sql);
$alerts = [];

while ($row = $result->fetch_assoc()) {
    $alerts[] = $row;
}

echo json_encode($alerts);
$db->close();
?>
