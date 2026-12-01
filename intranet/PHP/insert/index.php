<?php
/**
 *iruzkin berri bat gordeko du script honek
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

    $sql = "INSERT INTO iruzkinak (erabiltzaile_id, testua)
VALUES (:erabiltzaile_id, :testua)";

    $stmt = $pdo->prepare($sql);

// Bind values
    $stmt->bindParam(':erabiltzaile_id', $param->erabiltzaile_id, PDO::PARAM_INT);
    $stmt->bindParam(':testua', $param->testua);  // ez danian int edo bool ez da jarri behar ezer gehiago
    $stmt->execute();

//  konprobatu benetan gorde ala dala zerbait gaizki joan da.
    $rowsAffected = $stmt->rowCount();

    if ($rowsAffected > 0) {   // lerroren bat gehitu bada, hemen 0 baino gehiago egongo da
        $returnValue = ['msg' => "Success: inserted $rowsAffected iruzkin(s)."];
    } else {
// errorerik balego, hemen bidaltzen zaio js-ri ez dala ongi egin
        $returnValue = ['msg' => "fail: ez da iruzkina gorde."];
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
