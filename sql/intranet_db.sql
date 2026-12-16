-- Intranetaren datu-basea (MySQL)
-- Datu-basearekin egiten den guztia prozeduren bidez egiten da.

CREATE DATABASE IF NOT EXISTS intranet_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE intranet_db;

-- TAULAK
CREATE TABLE IF NOT EXISTS erabiltzaileak (
    id INT AUTO_INCREMENT PRIMARY KEY,
    izena VARCHAR(50) NOT NULL UNIQUE,
    pasahitza VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS iruzkinak (
    id INT AUTO_INCREMENT PRIMARY KEY,
    erabiltzaile_id INT NOT NULL,
    testua TEXT NOT NULL,
    data DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (erabiltzaile_id) REFERENCES erabiltzaileak(id)
);

-- PROZEDURAK
DROP PROCEDURE IF EXISTS erabiltzailea_egiaztatu;
DROP PROCEDURE IF EXISTS iruzkinak_lortu;
DROP PROCEDURE IF EXISTS iruzkina_gehitu;

DELIMITER //

CREATE PROCEDURE erabiltzailea_egiaztatu(IN p_izena VARCHAR(50), IN p_pasahitza VARCHAR(50))
BEGIN
    SELECT id, izena
    FROM erabiltzaileak
    WHERE izena = p_izena AND pasahitza = p_pasahitza;
END //

CREATE PROCEDURE iruzkinak_lortu()
BEGIN
    SELECT i.id, i.erabiltzaile_id, e.izena, i.testua, i.data
    FROM iruzkinak i
    JOIN erabiltzaileak e ON e.id = i.erabiltzaile_id
    ORDER BY i.data DESC, i.id DESC;
END //

CREATE PROCEDURE iruzkina_gehitu(IN p_erabiltzaile_id INT, IN p_testua TEXT)
BEGIN
    INSERT INTO iruzkinak (erabiltzaile_id, testua) VALUES (p_erabiltzaile_id, p_testua);
    SELECT ROW_COUNT() AS lerroak;
END //

DELIMITER ;

-- ERABILTZAILEAK
INSERT IGNORE INTO erabiltzaileak (izena, pasahitza) VALUES
    ('Luken', 'ALDATU'),
    ('Enol',  'ALDATU'),
    ('Asier', 'ALDATU');

-- Web-aplikazioaren erabiltzailea: prozedurak exekutatu bakarrik, eta zerbitzaritik bakarrik
CREATE USER IF NOT EXISTS 'intranet_web'@'localhost' IDENTIFIED BY 'ALDATU_PASAHITZA';
GRANT EXECUTE ON intranet_db.* TO 'intranet_web'@'localhost';
FLUSH PRIVILEGES;

-- Hurrengo urratsa: iruzkina_ezabatu prozedura, historikoa, triggerrak, funtzioak eta gertaerak
--   sudo mysql < intranet_db_erabiltzaileak.sql    (bistak, rolak, erabiltzaileak)
--   sudo mysql < intranet_db_automatizazioa.sql    (historikoa, triggerrak, gertaerak, pasahitzen hash-a)
