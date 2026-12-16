-- =====================================================================
--  TungTunning - 3. taldea - 2. erronka
--  intranet_db: prozedurak, historikoa, triggerrak, funtzioak, gertaerak
--  eta pasahitzak hash-ekin
--
--  Zerbitzaria: VM 111 (192.168.1.22), MySQL 8.4
--  Exekutatu root gisa:  sudo mysql < intranet_db_automatizazioa.sql
--  Behin baino gehiagotan exekuta daiteke (taulak IF NOT EXISTS,
--  errutinak DROP ... IF EXISTS + CREATE). Ez du daturik ezabatzen.
--
--  Edukia:
--    1. Taula berriak: historikoa, ataza_loga, eguneko_estatistikak
--    2. CRUD prozedurak (weba prozeduren bidez bakarrik)
--    2b. Pasahitzak hash-ekin (SHA-256 + gatza)
--    3. Triggerrak (historikoa + balidazioa)
--    4. Funtzioak
--    5. Ataza-prozedurak (IF, WHILE, HANDLER)
--    6. Gertaerak (EVENT)
--    7. Baimenak
-- =====================================================================

USE intranet_db;


-- =====================================================================
-- 1. TAULA BERRIAK
-- =====================================================================

-- Datu-aldaketen historikoa: zein taula, zer eragiketa, zein erregistro,
-- aurreko eta ondorengo balioak (JSON), nork eta noiz.
-- db_erabiltzailea = SESSION_USER(): konektatutako kontua (adib. intranet_web@localhost).
-- (CURRENT_USER()-k prozeduraren definitzailea emango luke, root.)
CREATE TABLE IF NOT EXISTS historikoa (
    id                BIGINT AUTO_INCREMENT PRIMARY KEY,
    taula             VARCHAR(64)  NOT NULL,
    eragiketa         ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    erregistro_id     INT          NOT NULL,
    datu_zaharrak     JSON         NULL,
    datu_berriak      JSON         NULL,
    db_erabiltzailea  VARCHAR(100) NOT NULL,
    app_erabiltzailea VARCHAR(50)  NULL,
    data              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_taula_data (taula, data)
);

-- Ataza automatikoen loga: zer exekutatu den, noiz eta nola amaitu den.
CREATE TABLE IF NOT EXISTS ataza_loga (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    ataza       VARCHAR(64)  NOT NULL,
    noiz        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    errenkadak  INT          NULL,
    egoera      ENUM('OK','ERROREA') NOT NULL,
    mezua       VARCHAR(255) NULL
);

-- Eguneko estatistikak (gertaera batek betetzen du gauero).
CREATE TABLE IF NOT EXISTS eguneko_estatistikak (
    eguna                DATE PRIMARY KEY,
    iruzkin_berriak      INT NOT NULL DEFAULT 0,
    iruzkin_ezabatuak    INT NOT NULL DEFAULT 0,
    erabiltzaile_berriak INT NOT NULL DEFAULT 0,
    aldaketak            INT NOT NULL DEFAULT 0
);


-- =====================================================================
-- 2. CRUD PROZEDURAK
--    Weba (intranet_web) prozedura hauen bidez bakarrik ibiltzen da.
--    Gehitu eta ezabatu prozedurek @app_erabiltzailea ezartzen dute,
--    triggerrek historikoan nork egin duen gorde dezaten.
-- =====================================================================

DROP PROCEDURE IF EXISTS erabiltzailea_egiaztatu;
DROP PROCEDURE IF EXISTS iruzkinak_lortu;
DROP PROCEDURE IF EXISTS iruzkina_gehitu;
DROP PROCEDURE IF EXISTS iruzkina_ezabatu;

DELIMITER //

-- Login: izena eta pasahitza zuzenak badira, id eta izena itzultzen ditu.
-- Pasahitza erabiltzailearen gatzarekin hashatzen da eta gordetako hash-arekin konparatu.
-- (gatza IS NULL: oraindik hashatu gabeko erabiltzailea. Bihurketa bitartean edo
-- huts egiten badu ere login-ak funtzionatzen jarraitzen du. Bihurtu ondoren
-- ez dago horrelakorik: triggerrek beti jartzen dute gatza.)
CREATE PROCEDURE erabiltzailea_egiaztatu(IN p_izena VARCHAR(50), IN p_pasahitza VARCHAR(50))
BEGIN
    SELECT id, izena
    FROM erabiltzaileak
    WHERE izena = p_izena
      AND (   pasahitza = SHA2(CONCAT(gatza, p_pasahitza), 256)
           OR (gatza IS NULL AND pasahitza = p_pasahitza));
END //

-- Iruzkin guztiak, berrienak lehenengo. app.js-k id, erabiltzaile_id,
-- izena eta testua behar ditu.
CREATE PROCEDURE iruzkinak_lortu()
BEGIN
    SELECT i.id, i.erabiltzaile_id, e.izena, i.testua, i.data
    FROM iruzkinak i
    JOIN erabiltzaileak e ON e.id = i.erabiltzaile_id
    ORDER BY i.data DESC, i.id DESC;
END //

-- Iruzkin berria gorde. lerroak = gordetako errenkada kopurua.
CREATE PROCEDURE iruzkina_gehitu(IN p_erabiltzaile_id INT, IN p_testua TEXT)
BEGIN
    SET @app_erabiltzailea = (SELECT izena FROM erabiltzaileak WHERE id = p_erabiltzaile_id);
    INSERT INTO iruzkinak (erabiltzaile_id, testua) VALUES (p_erabiltzaile_id, p_testua);
    SELECT ROW_COUNT() AS lerroak;
    SET @app_erabiltzailea = NULL;   -- saioan ez geratzeko
END //

-- Iruzkina ezabatu: egileak bakarrik ezaba dezake berea.
CREATE PROCEDURE iruzkina_ezabatu(IN p_id INT, IN p_erabiltzaile_id INT)
BEGIN
    SET @app_erabiltzailea = (SELECT izena FROM erabiltzaileak WHERE id = p_erabiltzaile_id);
    DELETE FROM iruzkinak WHERE id = p_id AND erabiltzaile_id = p_erabiltzaile_id;
    SELECT ROW_COUNT() AS lerroak;
    SET @app_erabiltzailea = NULL;   -- saioan ez geratzeko
END //

DELIMITER ;


-- =====================================================================
-- 2b. PASAHITZAK HASH-EKIN (SHA-256 + gatza)
--     Pasahitzak ez dira testu garbian gordetzen. Erabiltzaile bakoitzak
--     bere gatza (salt) du: pasahitza = SHA2(gatza + pasahitza, 256).
--     PHP-a ez da aldatzen: erabiltzailea_egiaztatu prozedurak egiten du
--     konparaketa. Pasahitz berriak triggerrek hashatzen dituzte.
-- =====================================================================

DROP PROCEDURE IF EXISTS pr_pasahitz_zutabeak;
DROP PROCEDURE IF EXISTS pr_pasahitzak_hashatu;
-- Bihurketan zehar hash-triggerrek ez dute jardun behar (bi aldiz ez hashatzeko)
DROP TRIGGER IF EXISTS trg_erabiltzaileak_bi_hash;
DROP TRIGGER IF EXISTS trg_erabiltzaileak_bu_hash;

DELIMITER //

-- gatza zutabea gehitu eta pasahitza luzatu (behin bakarrik)
CREATE PROCEDURE pr_pasahitz_zutabeak()
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS
                   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'erabiltzaileak' AND COLUMN_NAME = 'gatza') THEN
        ALTER TABLE erabiltzaileak
            MODIFY pasahitza VARCHAR(255) NOT NULL,
            ADD COLUMN gatza CHAR(16) NULL AFTER pasahitza;
    END IF;
END //

-- Testu garbian dauden pasahitzak (gatza IS NULL) hashatu. Transakzio batean:
-- denak ondo egiaztatzen badira COMMIT, bestela ROLLBACK eta errorea.
CREATE PROCEDURE pr_pasahitzak_hashatu()
BEGIN
    DECLARE v_guztira INT DEFAULT 0;
    DECLARE v_ondo    INT DEFAULT 0;

    DROP TEMPORARY TABLE IF EXISTS tmp_pasahitzak;
    CREATE TEMPORARY TABLE tmp_pasahitzak AS
        SELECT id, pasahitza FROM erabiltzaileak WHERE gatza IS NULL;
    SELECT COUNT(*) INTO v_guztira FROM tmp_pasahitzak;

    IF v_guztira > 0 THEN
        START TRANSACTION;
        -- Ezkerretik eskuinera: lehenik gatza, gero pasahitza gatz berriarekin
        UPDATE erabiltzaileak
           SET gatza = HEX(RANDOM_BYTES(8)),
               pasahitza = SHA2(CONCAT(gatza, pasahitza), 256)
         WHERE gatza IS NULL;
        SELECT COUNT(*) INTO v_ondo
          FROM erabiltzaileak e JOIN tmp_pasahitzak t ON t.id = e.id
         WHERE e.pasahitza = SHA2(CONCAT(e.gatza, t.pasahitza), 256);
        IF v_ondo = v_guztira THEN
            COMMIT;
        ELSE
            ROLLBACK;
            DROP TEMPORARY TABLE IF EXISTS tmp_pasahitzak;
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pasahitzen bihurketa ez da egiaztatu: ROLLBACK';
        END IF;
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_pasahitzak;
    SELECT v_guztira AS hashatutako_pasahitzak;
END //

DELIMITER ;

CALL pr_pasahitz_zutabeak();
CALL pr_pasahitzak_hashatu();
DROP PROCEDURE pr_pasahitz_zutabeak;
DROP PROCEDURE pr_pasahitzak_hashatu;

DELIMITER //

-- Erabiltzaile berria: gatz berria eta pasahitza hashatuta
CREATE TRIGGER trg_erabiltzaileak_bi_hash
BEFORE INSERT ON erabiltzaileak
FOR EACH ROW
BEGIN
    SET NEW.gatza = HEX(RANDOM_BYTES(8));
    SET NEW.pasahitza = SHA2(CONCAT(NEW.gatza, NEW.pasahitza), 256);
END //

-- Pasahitza aldatzen bada: gatz berria eta pasahitza hashatuta
CREATE TRIGGER trg_erabiltzaileak_bu_hash
BEFORE UPDATE ON erabiltzaileak
FOR EACH ROW
BEGIN
    IF NOT (NEW.pasahitza <=> OLD.pasahitza) THEN
        SET NEW.gatza = HEX(RANDOM_BYTES(8));
        SET NEW.pasahitza = SHA2(CONCAT(NEW.gatza, NEW.pasahitza), 256);
    END IF;
END //

DELIMITER ;


-- =====================================================================
-- 3. TRIGGERRAK
-- =====================================================================

DROP TRIGGER IF EXISTS trg_iruzkinak_bi_balidatu;
DROP TRIGGER IF EXISTS trg_iruzkinak_ai;
DROP TRIGGER IF EXISTS trg_iruzkinak_au;
DROP TRIGGER IF EXISTS trg_iruzkinak_ad;
DROP TRIGGER IF EXISTS trg_erabiltzaileak_ai;
DROP TRIGGER IF EXISTS trg_erabiltzaileak_au;
DROP TRIGGER IF EXISTS trg_erabiltzaileak_ad;

DELIMITER //

-- Balidazioa (BEFORE INSERT): hutsuneak kendu; hutsik edo luzeegia bada, errorea.
CREATE TRIGGER trg_iruzkinak_bi_balidatu
BEFORE INSERT ON iruzkinak
FOR EACH ROW
BEGIN
    SET NEW.testua = TRIM(NEW.testua);
    IF NEW.testua IS NULL OR NEW.testua = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Iruzkina ezin da hutsik egon';
    ELSEIF CHAR_LENGTH(NEW.testua) > 1000 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Iruzkina luzeegia da (gehienez 1000 karaktere)';
    END IF;
END //

-- iruzkinak -> historikoa
CREATE TRIGGER trg_iruzkinak_ai
AFTER INSERT ON iruzkinak
FOR EACH ROW
BEGIN
    INSERT INTO historikoa (taula, eragiketa, erregistro_id, datu_berriak, db_erabiltzailea, app_erabiltzailea)
    VALUES ('iruzkinak', 'INSERT', NEW.id,
            JSON_OBJECT('erabiltzaile_id', NEW.erabiltzaile_id, 'testua', NEW.testua, 'data', NEW.data),
            SESSION_USER(), @app_erabiltzailea);
END //

CREATE TRIGGER trg_iruzkinak_au
AFTER UPDATE ON iruzkinak
FOR EACH ROW
BEGIN
    -- Benetan zerbait aldatu bada bakarrik (<=> NULLekin ere konparatzen du)
    IF NOT (OLD.testua <=> NEW.testua) OR NOT (OLD.erabiltzaile_id <=> NEW.erabiltzaile_id) THEN
        INSERT INTO historikoa (taula, eragiketa, erregistro_id, datu_zaharrak, datu_berriak, db_erabiltzailea, app_erabiltzailea)
        VALUES ('iruzkinak', 'UPDATE', NEW.id,
                JSON_OBJECT('erabiltzaile_id', OLD.erabiltzaile_id, 'testua', OLD.testua),
                JSON_OBJECT('erabiltzaile_id', NEW.erabiltzaile_id, 'testua', NEW.testua),
                SESSION_USER(), @app_erabiltzailea);
    END IF;
END //

-- Ezabatutako iruzkinaren testua historikoan geratzen da (berreskura daiteke).
CREATE TRIGGER trg_iruzkinak_ad
AFTER DELETE ON iruzkinak
FOR EACH ROW
BEGIN
    INSERT INTO historikoa (taula, eragiketa, erregistro_id, datu_zaharrak, db_erabiltzailea, app_erabiltzailea)
    VALUES ('iruzkinak', 'DELETE', OLD.id,
            JSON_OBJECT('erabiltzaile_id', OLD.erabiltzaile_id, 'testua', OLD.testua, 'data', OLD.data),
            SESSION_USER(), @app_erabiltzailea);
END //

-- erabiltzaileak -> historikoa. Pasahitza EZ da inoiz gordetzen.
CREATE TRIGGER trg_erabiltzaileak_ai
AFTER INSERT ON erabiltzaileak
FOR EACH ROW
BEGIN
    INSERT INTO historikoa (taula, eragiketa, erregistro_id, datu_berriak, db_erabiltzailea, app_erabiltzailea)
    VALUES ('erabiltzaileak', 'INSERT', NEW.id, JSON_OBJECT('izena', NEW.izena),
            SESSION_USER(), @app_erabiltzailea);
END //

CREATE TRIGGER trg_erabiltzaileak_au
AFTER UPDATE ON erabiltzaileak
FOR EACH ROW
BEGIN
    INSERT INTO historikoa (taula, eragiketa, erregistro_id, datu_zaharrak, datu_berriak, db_erabiltzailea, app_erabiltzailea)
    VALUES ('erabiltzaileak', 'UPDATE', NEW.id,
            JSON_OBJECT('izena', OLD.izena),
            JSON_OBJECT('izena', NEW.izena,
                        'pasahitza_aldatuta', IF(OLD.pasahitza <=> NEW.pasahitza, FALSE, TRUE)),
            SESSION_USER(), @app_erabiltzailea);
END //

CREATE TRIGGER trg_erabiltzaileak_ad
AFTER DELETE ON erabiltzaileak
FOR EACH ROW
BEGIN
    INSERT INTO historikoa (taula, eragiketa, erregistro_id, datu_zaharrak, db_erabiltzailea, app_erabiltzailea)
    VALUES ('erabiltzaileak', 'DELETE', OLD.id, JSON_OBJECT('izena', OLD.izena),
            SESSION_USER(), @app_erabiltzailea);
END //

DELIMITER ;


-- =====================================================================
-- 4. FUNTZIOAK
-- =====================================================================

DROP FUNCTION IF EXISTS fn_iruzkin_kopurua;
DROP FUNCTION IF EXISTS fn_aldaketa_kopurua;
DROP FUNCTION IF EXISTS fn_azken_aldaketa;

DELIMITER //

-- Erabiltzaile batek idatzitako iruzkin kopurua.
CREATE FUNCTION fn_iruzkin_kopurua(p_erabiltzaile_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_kop INT DEFAULT 0;
    SELECT COUNT(*) INTO v_kop FROM iruzkinak WHERE erabiltzaile_id = p_erabiltzaile_id;
    RETURN v_kop;
END //

-- Azken N egunetako aldaketa kopurua taula batean (NULL = taula guztiak).
CREATE FUNCTION fn_aldaketa_kopurua(p_taula VARCHAR(64), p_egunak INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_kop INT DEFAULT 0;
    IF p_egunak IS NULL OR p_egunak < 1 THEN
        SET p_egunak = 1;
    END IF;
    SELECT COUNT(*) INTO v_kop
    FROM historikoa
    WHERE (p_taula IS NULL OR taula = p_taula)
      AND data >= NOW() - INTERVAL p_egunak DAY;
    RETURN v_kop;
END //

-- Erregistro baten azken aldaketa testu gisa: 'DELETE | 2026-12-14 10:32 | Luken'
CREATE FUNCTION fn_azken_aldaketa(p_taula VARCHAR(64), p_id INT)
RETURNS VARCHAR(200)
READS SQL DATA
BEGIN
    DECLARE v_emaitza VARCHAR(200) DEFAULT NULL;
    SELECT CONCAT(eragiketa, ' | ', DATE_FORMAT(data, '%Y-%m-%d %H:%i'), ' | ',
                  COALESCE(app_erabiltzailea, db_erabiltzailea))
      INTO v_emaitza
    FROM historikoa
    WHERE taula = p_taula AND erregistro_id = p_id
    ORDER BY id DESC
    LIMIT 1;
    RETURN COALESCE(v_emaitza, 'Aldaketarik ez');
END //

DELIMITER ;


-- =====================================================================
-- 5. ATAZA-PROZEDURAK (gertaerek deitzen dituzte; eskuz CALL bidez ere bai)
-- =====================================================================

DROP PROCEDURE IF EXISTS pr_historikoa_garbitu;
DROP PROCEDURE IF EXISTS pr_eguneko_estatistikak;

DELIMITER //

-- N egun baino zaharragoa den historikoa ezabatu, 5000ko loteka.
-- Historikoa bakarrik; taula nagusiak ez dira ukitzen.
CREATE PROCEDURE pr_historikoa_garbitu(IN p_egunak INT)
BEGIN
    DECLARE v_guztira INT DEFAULT 0;
    DECLARE v_lotea   INT DEFAULT 1;
    DECLARE v_mezua   VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_mezua = MESSAGE_TEXT;
        INSERT INTO ataza_loga (ataza, errenkadak, egoera, mezua)
        VALUES ('historikoa_garbitu', v_guztira, 'ERROREA', v_mezua);
        RESIGNAL;
    END;

    IF p_egunak IS NULL OR p_egunak < 30 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gutxienez 30 egun mantendu behar dira';
    END IF;

    WHILE v_lotea > 0 DO
        DELETE FROM historikoa WHERE data < NOW() - INTERVAL p_egunak DAY LIMIT 5000;
        SET v_lotea   = ROW_COUNT();
        SET v_guztira = v_guztira + v_lotea;
    END WHILE;

    INSERT INTO ataza_loga (ataza, errenkadak, egoera, mezua)
    VALUES ('historikoa_garbitu', v_guztira, 'OK', CONCAT(p_egunak, ' egun baino zaharragoak ezabatuta'));
END //

-- Egun baten estatistikak (NULL = atzo). Berriz exekutatzean eguneratu egiten da.
CREATE PROCEDURE pr_eguneko_estatistikak(IN p_eguna DATE)
BEGIN
    DECLARE v_berriak, v_ezabatuak, v_erabiltzaileak, v_aldaketak INT DEFAULT 0;
    DECLARE v_mezua VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_mezua = MESSAGE_TEXT;
        INSERT INTO ataza_loga (ataza, errenkadak, egoera, mezua)
        VALUES ('eguneko_estatistikak', 0, 'ERROREA', v_mezua);
        RESIGNAL;
    END;

    IF p_eguna IS NULL THEN
        SET p_eguna = CURDATE() - INTERVAL 1 DAY;
    END IF;

    SELECT COALESCE(SUM(taula = 'iruzkinak'      AND eragiketa = 'INSERT'), 0),
           COALESCE(SUM(taula = 'iruzkinak'      AND eragiketa = 'DELETE'), 0),
           COALESCE(SUM(taula = 'erabiltzaileak' AND eragiketa = 'INSERT'), 0),
           COUNT(*)
      INTO v_berriak, v_ezabatuak, v_erabiltzaileak, v_aldaketak
    FROM historikoa
    WHERE data >= p_eguna AND data < p_eguna + INTERVAL 1 DAY;

    INSERT INTO eguneko_estatistikak (eguna, iruzkin_berriak, iruzkin_ezabatuak, erabiltzaile_berriak, aldaketak)
    VALUES (p_eguna, v_berriak, v_ezabatuak, v_erabiltzaileak, v_aldaketak) AS berria
    ON DUPLICATE KEY UPDATE
        iruzkin_berriak      = berria.iruzkin_berriak,
        iruzkin_ezabatuak    = berria.iruzkin_ezabatuak,
        erabiltzaile_berriak = berria.erabiltzaile_berriak,
        aldaketak            = berria.aldaketak;

    INSERT INTO ataza_loga (ataza, errenkadak, egoera, mezua)
    VALUES ('eguneko_estatistikak', 1, 'OK', CONCAT('Eguna: ', p_eguna));
END //

DELIMITER ;


-- =====================================================================
-- 6. GERTAERAK (EVENT)
--    event_scheduler = ON behar da (VM 111-n jada ON dago).
-- =====================================================================

DROP EVENT IF EXISTS ev_eguneko_estatistikak;
DROP EVENT IF EXISTS ev_historikoa_garbitu;

-- Egunero 00:05ean: atzoko estatistikak.
CREATE EVENT ev_eguneko_estatistikak
ON SCHEDULE EVERY 1 DAY
STARTS (CURDATE() + INTERVAL 1 DAY + INTERVAL 5 MINUTE)
ON COMPLETION PRESERVE
ENABLE
COMMENT 'Egunero 00:05: atzoko estatistikak'
DO CALL pr_eguneko_estatistikak(NULL);

-- Igandero 03:00etan: urtebete baino zaharragoa den historikoa garbitu.
CREATE EVENT ev_historikoa_garbitu
ON SCHEDULE EVERY 1 WEEK
STARTS (CURDATE() + INTERVAL (6 - WEEKDAY(CURDATE())) DAY + INTERVAL 3 HOUR)
ON COMPLETION PRESERVE
ENABLE
COMMENT 'Igandero 03:00: 365 egun baino zaharragoa den historikoa ezabatu'
DO CALL pr_historikoa_garbitu(365);


-- =====================================================================
-- 7. BAIMENAK
-- =====================================================================

-- Webak prozedurak exekutatu behar ditu.
GRANT EXECUTE ON intranet_db.* TO 'intranet_web'@'localhost';

-- Pribilegio minimoa: weba prozeduren bidez bakarrik dabil, beraz taulen gaineko
-- baimen zuzenak kentzen dira (2026-12-14, weba probatuta). IF EXISTS: baimena ez badago, ez du errorerik ematen.
REVOKE IF EXISTS SELECT, INSERT ON intranet_db.* FROM 'intranet_web'@'localhost';
REVOKE IF EXISTS DELETE ON intranet_db.iruzkinak FROM 'intranet_web'@'localhost';
