<?php
header('Content-Type: application/json');
error_reporting(E_ALL);
ini_set('display_errors', 1);
ini_set('display_staturp_errors')

require_once 'db_config.php';

function respond($success, $data = null, $error = null) {
    echo json_encode([
        'success' => $success,
        'data' => $data,
        'error' => $error
    ]);
    exit();
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

$userId = $input['user_id'] ?? '';
$title = $input['title'] ?? '';
$amount = $input['amount'] ?? '';
$type = $input['type'] ?? '';
$category = $input['category'] ?? '';
$date = $input['date'] ?? '';
$note = $input['note'] ?? '';

if (empty($userId) || empty($title) || empty($amount) || empty($type) || empty($category) || empty($date)) {
    respond(false, null, 'Missing required fields');
}

$conn = getDB();

$stmt = $conn->prepare("INSERT INTO expenses (user_id, title, amount, type, category, date, note, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, NOW())");
$stmt->bind_param("isdssss", $userId, $title, $amount, $type, $category, $date, $note);

if ($stmt->execute()) {
    respond(true, ['id' => $conn->insert_id]);
} else {
    respond(false, null, 'Failed to add expense: ' . $stmt->error);
}

$stmt->close();
$conn->close();
?>