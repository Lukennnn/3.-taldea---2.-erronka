#!/bin/bash
# 1. erronkako WordPress-a DMZ-ko zerbitzarira migratu (VM 112)
set -e
R=$1                       # PCko karpeta (argumentu gisa)
PC=http://192.168.71.203/$R
W=/var/www/html
ZAHARRA=http://localhost/3taldea
BERRIA=https://192.168.71.240:8443

cd /tmp
echo "== 1. Deskargatu =="
wget -q -O db.sql $PC/db.sql
wget -q -O wpc.tgz $PC/wpc.tgz
ls -lh db.sql wpc.tgz

echo "== 2. Datu-basea inportatu =="
mysql wordpress < db.sql

echo "== 3. wp-content kopiatu =="
rm -rf $W/wp-content
tar -xzf wpc.tgz -C $W
chown -R www-data:www-data $W
chmod -R g+w $W

echo "== 4. URLak aldatu (wp-cli search-replace) =="
[ -f /usr/local/bin/wp ] || { wget -q -O /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar; chmod +x /usr/local/bin/wp; }
cd $W
sudo -u www-data HTTP_HOST=192.168.71.240:8443 wp search-replace "$ZAHARRA" "$BERRIA" --all-tables --skip-columns=guid --quiet
sudo -u www-data HTTP_HOST=192.168.71.240:8443 wp option get siteurl
sudo -u www-data HTTP_HOST=192.168.71.240:8443 wp plugin list --fields=name,status
rm -f /tmp/db.sql /tmp/wpc.tgz

echo -n "Hasiera orria: "; curl -sk -o /dev/null -w "%{http_code}\n" -H "Host: 192.168.71.240:8443" https://localhost/
echo AMAITUTA
