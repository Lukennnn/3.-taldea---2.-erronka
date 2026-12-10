<?php
$host = 'localhost';
$db   = 'intranet_db';
$user = 'intranet_web';
$pass = '';
$charset = 'utf8mb4';

$dsn = "mysql:host=$host;dbname=$db;charset=$charset";
$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false,
];

try {
    $pdo = new PDO($dsn, $user, $pass, $options);

    $raw = stripslashes($_POST['param']);
    $param = json_decode($raw);

    // Iruzkina bere egileak bakarrik ezaba dezake
    $sql = "DELETE FROM iruzkinak WHERE id = :id AND erabiltzaile_id = :erabiltzaile_id";
    $stmt = $pdo->prepare($sql);
    $stmt->bindParam(':id', $param->id, PDO::PARAM_INT);
    $stmt->bindParam(':erabiltzaile_id', $param->erabiltzaile_id, PDO::PARAM_INT);
    $stmt->execute();

    $rowsAffected = $stmt->rowCount();

    if ($rowsAffected > 0) {
        $returnValue = ['msg' => "Success: deleted $rowsAffected iruzkin(s)."];
    } else {
        $returnValue = ['msg' => "fail: ez da iruzkina ezabatu."];
    }

    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($returnValue);

} catch (\PDOException $e) {
    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode([
        'msg' => 'error',
        'data' => 0,
    ]);
    exit();
}

?>
