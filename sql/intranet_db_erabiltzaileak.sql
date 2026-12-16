-- =====================================================================
--  TungTunning - 3. taldea - 2. erronka
--  intranet_db: bistak, rolak, erabiltzaileak eta baimenak
--
--  Zerbitzaria: VM 111 (192.168.1.22), MySQL 8.4
--  Exekutatu root gisa:  sudo mysql < intranet_db_erabiltzaileak.sql
--  Behin baino gehiagotan exekuta daiteke. Lehendik dauden erabiltzaileen
--  pasahitzak EZ dira aldatzen (CREATE USER IF NOT EXISTS).
--  Pasahitzak: 'ALDATU' (zerbitzarian benetakoak jarri).
--
--  Diseinua (pribilegio minimoa):
--    - Sailetako langileek bistak bakarrik irakur ditzakete (ez taulak).
--    - Baimenak ROLETAN daude; erabiltzaileek rola jasotzen dute.
--    - Administratzailea sare lokaletik bakarrik (192.168.1.%), ez kanpotik.
--    - Weba (intranet_web): prozedurak bakarrik (ikus intranet_db_automatizazioa.sql).
-- =====================================================================

USE intranet_db;


-- =====================================================================
-- 1. ADMINISTRATZAILEA: sare lokaletik bakarrik
-- =====================================================================

CREATE USER IF NOT EXISTS 'admin_intranet'@'192.168.1.%' IDENTIFIED BY 'ALDATU';
GRANT ALL PRIVILEGES ON intranet_db.* TO 'admin_intranet'@'192.168.1.%';
GRANT SELECT ON mysql.* TO 'admin_intranet'@'192.168.1.%';
GRANT CREATE USER, ROLE_ADMIN ON *.* TO 'admin_intranet'@'192.168.1.%' WITH GRANT OPTION;


-- =====================================================================
-- 2. BISTAK (ikuspegiak)
--    v_erabiltzaileak: erabiltzaileen zerrenda, pasahitzik eta gatzik gabe.
--    v_iruzkinak:      iruzkin guztiak, egilearen id-arekin.
-- =====================================================================

CREATE OR REPLACE DEFINER = 'admin_intranet'@'192.168.1.%' SQL SECURITY DEFINER
VIEW v_erabiltzaileak AS
    SELECT id, izena FROM erabiltzaileak;

CREATE OR REPLACE DEFINER = 'admin_intranet'@'192.168.1.%' SQL SECURITY DEFINER
VIEW v_iruzkinak AS
    SELECT id, erabiltzaile_id, testua, data FROM iruzkinak;


-- =====================================================================
-- 3. ROLAK (pribilegio-taldeak)
--    rola_irakurlea: bistak irakurri bakarrik (sailak)
--    rola_admin:     intranet_db osoa (IT saila)
-- =====================================================================

CREATE ROLE IF NOT EXISTS 'rola_irakurlea', 'rola_admin';

GRANT SELECT ON intranet_db.v_erabiltzaileak TO 'rola_irakurlea';
GRANT SELECT ON intranet_db.v_iruzkinak      TO 'rola_irakurlea';

GRANT ALL PRIVILEGES ON intranet_db.* TO 'rola_admin' WITH GRANT OPTION;


-- =====================================================================
-- 4. SAILETAKO ERABILTZAILEAK eta haien rolak
-- =====================================================================

CREATE USER IF NOT EXISTS 'Arreta-Tuning'@'%'    IDENTIFIED BY 'ALDATU';
CREATE USER IF NOT EXISTS 'Finantzak-Tuning'@'%' IDENTIFIED BY 'ALDATU';
CREATE USER IF NOT EXISTS 'Tailer-Tuning'@'%'    IDENTIFIED BY 'ALDATU';
CREATE USER IF NOT EXISTS 'IT-Tuning'@'%'        IDENTIFIED BY 'ALDATU';

GRANT 'rola_irakurlea' TO 'Arreta-Tuning'@'%', 'Finantzak-Tuning'@'%', 'Tailer-Tuning'@'%';
GRANT 'rola_admin'     TO 'IT-Tuning'@'%';

-- Saioa hastean rola automatikoki aktibatu
SET DEFAULT ROLE ALL TO 'Arreta-Tuning'@'%', 'Finantzak-Tuning'@'%', 'Tailer-Tuning'@'%', 'IT-Tuning'@'%';

-- Lehen zuzenean emandako baimenak kendu: orain roletik datoz.
-- IF EXISTS: baimena ez badago, ez du errorerik ematen.
REVOKE IF EXISTS SELECT ON intranet_db.v_erabiltzaileak FROM 'Arreta-Tuning'@'%', 'Finantzak-Tuning'@'%', 'Tailer-Tuning'@'%';
REVOKE IF EXISTS SELECT ON intranet_db.v_iruzkinak      FROM 'Arreta-Tuning'@'%', 'Finantzak-Tuning'@'%', 'Tailer-Tuning'@'%';
REVOKE IF EXISTS ALL PRIVILEGES ON intranet_db.* FROM 'IT-Tuning'@'%';
REVOKE IF EXISTS GRANT OPTION   ON intranet_db.* FROM 'IT-Tuning'@'%';


-- =====================================================================
-- 5. EGIAZTAPENA
-- =====================================================================
-- SHOW GRANTS FOR 'Arreta-Tuning'@'%';                          -- rola bakarrik
-- SHOW GRANTS FOR 'Arreta-Tuning'@'%' USING 'rola_irakurlea';   -- benetako baimenak
-- SELECT * FROM mysql.role_edges;
