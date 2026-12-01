<?php
/**
 *erabiltzailea eta pasahitza konprobatuko ditu script honek
 */

// Datubasera konexio ezarpenak
$host = 'localhost';
$db   = 'intranet_db';
$user = 'intranet_web';
$pass = '';
$charset = 'utf8mb4';

// Data Source Name (DSN)
$dsn = "mysql:host=$host;dbname=$db;charset=$charset";
$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION, // Throw exceptions on error
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,       // Fetch results as associative arrays
    PDO::ATTR_EMULATE_PREPARES   => false,                  // Use native prepared statements
];

try {
// konexioa ezarri
    $pdo = new PDO($dsn, $user, $pass, $options);

//   Irakurri js-tik bidali duguna. Gogoratu POST batean 'param' izenakin doala
    $raw = stripslashes($_POST['param']);
//  JSON objektura bihurtu
    $param = json_decode($raw);

// idatzi select-a eta exekutatu
    $sql = "SELECT id, izena FROM erabiltzaileak WHERE izena = :izena AND pasahitza = :pasahitza";
    $stmt = $pdo->prepare($sql);
    $stmt->bindParam(':izena', $param->erabiltzailea);
    $stmt->bindParam(':pasahitza', $param->pasahitza);
    $stmt->execute();
// emaitza array baten sartu
    $datuak = $stmt->fetchAll();

//  konprobatu erabiltzailea aurkitu dela
    $rowsAffected = $stmt->rowCount();

    if ($rowsAffected > 0) {
        $returnValue = ['msg' => 'success', 'data' => $datuak];
    } else {
        $returnValue = ['msg' => 'fail', 'data' => 0];
    }

// Hemen egiten da emaitzaren 'bidalketa' js-ri.
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($returnValue);

} catch (\PDOException $e) {
// Handle connection or query errors
    http_response_code(500); // Set status code to 500 (Internal Server Error)
// HTTP goiburua idatzi JSON formatuan emateko erantzuna
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode([
        'msg' => 'error',
        'data' => 0,
    ]);
    exit();
}

?>
