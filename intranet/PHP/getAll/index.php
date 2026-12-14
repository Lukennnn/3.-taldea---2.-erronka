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

    // Datu-basearekin prozeduren bidez bakarrik
    $sql = "CALL iruzkinak_lortu()";
    $stmt = $pdo->prepare($sql);
    $stmt->execute();
    $datuak = $stmt->fetchAll();
    $stmt->closeCursor();

    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['msg' => 'success','data' => $datuak], JSON_PRETTY_PRINT);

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
