#! VM 111 (intraneta) root shell-ean idazteko: jQuery lokalean (WAE KP2)
cd /var/www/html/intranet
wget -qO js/jquery.min.js https://code.jquery.com/jquery-3.7.1.min.js
sed -i 's#https://code.jquery.com/jquery-3.7.1.min.js#js/jquery.min.js#' index.html
clear
grep -n script index.html; ls -l js
