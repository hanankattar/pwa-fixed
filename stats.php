<?php
require_once 'db.php';

$db = getDB();

$active   = $db->query("SELECT COUNT(*) AS c FROM reports WHERE status='active'")->fetch_assoc()['c'];
$today    = $db->query("SELECT COUNT(*) AS c FROM reports WHERE DATE(created_at)=CURDATE()")->fetch_assoc()['c'];
$resolved = $db->query("SELECT COUNT(*) AS c FROM reports WHERE status='resolved' AND DATE(created_at)=CURDATE()")->fetch_assoc()['c'];

echo json_encode([
    'active_alerts'  => (int)$active,
    'reports_today'  => (int)$today,
    'resolved_today' => (int)$resolved,
]);

$db->close();
?>
