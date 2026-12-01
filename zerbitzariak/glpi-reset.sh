#!/bin/bash
# GLPI: web bidezko instalaziorako prestatu (datu-base hutsa + instalatzailea)
set -e
V=12.0.2
echo "== 1. GLPI datu-basea hustu =="
mysql -e "DROP DATABASE IF EXISTS glpi; CREATE DATABASE glpi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
PW=$(openssl rand -hex 6)
mysql -e "ALTER USER 'glpi'@'localhost' IDENTIFIED BY '$PW'; GRANT ALL PRIVILEGES ON glpi.* TO 'glpi'@'localhost'; FLUSH PRIVILEGES;"

echo "== 2. Konfigurazioa kendu eta instalatzailea berreskuratu =="
rm -f /var/www/glpi/config/config_db.php /var/www/glpi/config/glpicrypt.key
cd /tmp
[ -f glpi-$V.tgz ] || wget -q https://github.com/glpi-project/glpi/releases/download/$V/glpi-$V.tgz
tar -xzf glpi-$V.tgz glpi/install/install.php
cp glpi/install/install.php /var/www/glpi/install/install.php
chown -R www-data:www-data /var/www/glpi
echo -n "Instalatzailea (kodea): "; curl -sk -o /dev/null -w "%{http_code}\n" https://localhost/glpi/install/install.php

echo
echo "=============================================="
echo " GLPI web instalaziorako datuak:"
echo "   SQL zerbitzaria:  localhost"
echo "   SQL erabiltzailea: glpi"
echo "   SQL pasahitza:     $PW"
echo "   Datu-basea:        glpi"
echo "=============================================="
