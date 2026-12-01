#!/bin/bash
# VM 112 wordpress-dmz: VM 111-ren klona -> DMZ-ko WordPress zerbitzaria
set -e
IP=192.168.20.21
GW=192.168.20.254
KANPOKO_URL=https://$IP

echo "== 1. Izena eta sarea (DMZ) =="
hostnamectl set-hostname wordpress-dmz
sed -i "s/intranet/wordpress-dmz/g" /etc/hosts
sed -i "s#192.168.1.22#$IP#g; s#192.168.1.1\b#$GW#g" /etc/netplan/*.yaml
grep -h -E "addresses|via|- 192" /etc/netplan/*.yaml
rm -f /etc/ssh/ssh_host_*; dpkg-reconfigure openssh-server >/dev/null 2>&1
rm -f /etc/machine-id; systemd-machine-id-setup >/dev/null

echo "== 2. Klonatutakoa kendu (intraneta, GLPI, SFTP) =="
a2disconf glpi >/dev/null 2>&1 || true
rm -f /etc/apache2/conf-available/glpi.conf
rm -rf /var/www/html/intranet /var/www/glpi /var/lib/glpi /var/log/glpi /etc/glpi
mysql -e "DROP DATABASE IF EXISTS intranet_db; DROP DATABASE IF EXISTS glpi; DROP USER IF EXISTS 'intranet_web'@'localhost'; DROP USER IF EXISTS 'glpi'@'localhost';"
for u in luken enol asier; do userdel -r $u 2>/dev/null || true; done
groupdel sftp 2>/dev/null || true
rm -rf /srv/sftp
rm -f /etc/cron.d/glpi

echo "== 3. PHP moduluak eta mugak (WordPress) =="
apt-get update -qq
apt-get install -y -qq php-mysql php-xml php-mbstring php-curl php-zip php-gd php-intl unzip >/dev/null
PHPV=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
cat > /etc/php/$PHPV/apache2/conf.d/99-wordpress.ini <<'EOF'
upload_max_filesize = 512M
post_max_size = 512M
memory_limit = 256M
max_execution_time = 300
EOF

echo "== 4. HTTPS: ziurtagiri berria (CN=$IP) =="
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/apache2/ssl/wordpress.key -out /etc/apache2/ssl/wordpress.crt \
  -subj "/C=ES/ST=Gipuzkoa/L=Eibar/O=Tung-Tuning/CN=$IP" 2>/dev/null
sed -i "s#/etc/apache2/ssl/intranet#/etc/apache2/ssl/wordpress#g" /etc/apache2/sites-available/default-ssl.conf
rm -f /etc/apache2/ssl/intranet.*
sed -i "s#Redirect permanent / .*#Redirect permanent / $KANPOKO_URL/#" /etc/apache2/sites-available/000-default.conf
# .htaccess (WordPress-en esteka iraunkorrak)
cat > /etc/apache2/conf-available/wordpress.conf <<'EOF'
<Directory /var/www/html>
    AllowOverride All
</Directory>
EOF
a2enconf wordpress >/dev/null
a2enmod rewrite ssl >/dev/null

echo "== 5. WordPress deskargatu =="
cd /tmp
wget -q https://es.wordpress.org/latest-es_ES.tar.gz -O wp.tgz
tar -xzf wp.tgz
rm -f /var/www/html/index.html
cp -r wordpress/. /var/www/html/
rm -rf wordpress wp.tgz

echo "== 6. Datu-basea =="
PW=$(openssl rand -hex 12)
mysql -e "CREATE DATABASE IF NOT EXISTS wordpress CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'wordpress'@'localhost' IDENTIFIED BY '$PW';
ALTER USER 'wordpress'@'localhost' IDENTIFIED BY '$PW';
GRANT ALL PRIVILEGES ON wordpress.* TO 'wordpress'@'localhost'; FLUSH PRIVILEGES;"
cd /var/www/html
cp wp-config-sample.php wp-config.php
sed -i "s/database_name_here/wordpress/; s/username_here/wordpress/; s/password_here/$PW/" wp-config.php
# HTTPS pfSense-ren atzean (8443 ataka)
sed -i "/^require_once ABSPATH/i define('WP_HOME', 'https://' . \$_SERVER['HTTP_HOST']);\ndefine('WP_SITEURL', 'https://' . \$_SERVER['HTTP_HOST']);\n" wp-config.php
grep -n "WP_HOME\|WP_SITEURL" wp-config.php
SALT=$(wget -qO- https://api.wordpress.org/secret-key/1.1/salt/)
php -r '
$f="wp-config.php"; $c=file_get_contents($f);
$c=preg_replace("/define\(\s*.(AUTH|SECURE_AUTH|LOGGED_IN|NONCE)_(KEY|SALT).*\n/","",$c);
$c=str_replace("/**#@-*/", $argv[1]."\n/**#@-*/", $c);
file_put_contents($f,$c);' "$SALT"
chown -R www-data:www-data /var/www/html
chmod -R g+w /var/www/html
php -l wp-config.php

systemctl restart apache2
echo -n "WordPress (kodea): "; curl -sk -o /dev/null -w "%{http_code}\n" https://localhost/wp-admin/install.php
echo "AMAITUTA - berrabiarazi: reboot"
