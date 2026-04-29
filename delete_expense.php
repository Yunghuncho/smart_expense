<?php
header('Content-Type: application/json');
error_reporting(E_ALL);
ini_set('display_errors', 1);

require_once 'db_config.php';

function respond($success, $data = null, $error = null) {
    echo json_encode([
        'success' => $success,
        'data' => $data,
        'error' => $error
    ]);
    exit();
}

$input = json_decode(file_get_contents('php://input'), true);

$id = $input['id'] ?? '';
$userId = $input['user_id'] ?? '';

if (empty($id) || empty($userId)) {
    respond(false, null, 'ID and User ID are required');
}

$conn = getDB();

// Verify ownership before deleting
$stmt = $conn->prepare("DELETE FROM expenses WHERE id = ? AND user_id = ?");
$stmt->bind_param("ii", $id, $userId);

if ($stmt->execute()) {
    if ($stmt->affected_rows > 0) {
        respond(true, ['message' => 'Expense deleted successfully']);
    } else {
        respond(false, null, 'Expense not found or not authorized');
    }
} else {
    respond(false, null, 'Failed to delete expense: ' . $stmt->error);
}

$stmt->close();
$conn->close();
?>