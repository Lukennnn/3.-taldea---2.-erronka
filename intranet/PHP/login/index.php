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

    $sql = "SELECT id, izena FROM erabiltzaileak WHERE izena = :izena AND pasahitza = :pasahitza";
    $stmt = $pdo->prepare($sql);
    $stmt->bindParam(':izena', $param->erabiltzailea);
    $stmt->bindParam(':pasahitza', $param->pasahitza);
    $stmt->execute();
    $datuak = $stmt->fetchAll();

    $rowsAffected = $stmt->rowCount();

    if ($rowsAffected > 0) {
        $returnValue = ['msg' => 'success', 'data' => $datuak];
    } else {
        $returnValue = ['msg' => 'fail', 'data' => 0];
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
