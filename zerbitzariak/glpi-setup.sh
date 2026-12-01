#!/bin/bash
# GLPI intranet zerbitzarian (Apache + PHP 8.5 + MySQL), https://.../glpi/
set -e
V=12.0.2

echo "== 1. GLPI-k behar dituen PHP luzapenak =="
apt-get install -y php-curl php-gd php-intl php-xml php-mbstring php-zip php-bz2 php-bcmath php-ldap

echo "== 2. GLPI $V deskargatu =="
cd /tmp
[ -f glpi-$V.tgz ] || wget -q https://github.com/glpi-project/glpi/releases/download/$V/glpi-$V.tgz
rm -rf /var/www/glpi
tar -xzf glpi-$V.tgz -C /var/www/
chown -R www-data:www-data /var/www/glpi

echo "== 3. Datu-basea eta erabiltzailea (pasahitza zerbitzarian sortuta) =="
PW=$(openssl rand -hex 12)
mysql -e "CREATE DATABASE IF NOT EXISTS glpi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'glpi'@'localhost' IDENTIFIED BY '$PW';
ALTER USER 'glpi'@'localhost' IDENTIFIED BY '$PW';
GRANT ALL PRIVILEGES ON glpi.* TO 'glpi'@'localhost';
FLUSH PRIVILEGES;"

echo "== 4. GLPI instalatu (kontsolatik) =="
cd /var/www/glpi
sudo -u www-data php bin/console database:install -n \
  --db-host=localhost --db-name=glpi --db-user=glpi --db-password="$PW" \
  --default-language=es_ES
rm -f /var/www/glpi/install/install.php

echo "== 5. Apache: /glpi helbidea =="
cat > /etc/apache2/conf-available/glpi.conf <<'EOF'
Alias /glpi /var/www/glpi/public
<Directory /var/www/glpi/public>
    Require all granted
    RewriteEngine On
    RewriteCond %{HTTP:Authorization} ^(.+)$
    RewriteRule .* - [E=HTTP_AUTHORIZATION:%{HTTP:Authorization}]
    RewriteCond %{REQUEST_FILENAME} !-f
    RewriteRule ^(.*)$ index.php [QSA,L]
</Directory>
EOF
a2enmod rewrite
a2enconf glpi
INI=$(ls /etc/php/*/apache2/php.ini | head -1)
sed -i 's/^;\?session.cookie_httponly.*/session.cookie_httponly = On/' "$INI"
systemctl restart apache2

echo "== 6. Intranetaren GLPI esteka zerbitzari honetara =="
sed -i 's#http://192.168.71.213/glpi/#/glpi/#' /var/www/html/intranet/*.html

echo "== 7. Proba =="
echo -n "GLPI (kodea): "; curl -sk -o /dev/null -w "%{http_code}\n" https://localhost/glpi/
echo "AMAITUTA"
