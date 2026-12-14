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

    // Datu-basearekin prozeduren bidez bakarrik
    $sql = "CALL iruzkina_gehitu(:erabiltzaile_id, :testua)";
    $stmt = $pdo->prepare($sql);
    $stmt->bindParam(':erabiltzaile_id', $param->erabiltzaile_id, PDO::PARAM_INT);
    $stmt->bindParam(':testua', $param->testua);
    $stmt->execute();
    $lerroa = $stmt->fetch();
    $stmt->closeCursor();

    // Prozedurak "lerroak" zutabean itzultzen du gordetako errenkada kopurua
    $rowsAffected = $lerroa ? (int) $lerroa['lerroak'] : 0;

    if ($rowsAffected > 0) {
        $returnValue = ['msg' => "Success: inserted $rowsAffected iruzkin(s)."];
    } else {
        $returnValue = ['msg' => "fail: ez da iruzkina gorde."];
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
