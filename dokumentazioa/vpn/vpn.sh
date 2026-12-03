#!/bin/bash
# Telelanerako VPNa pfSense-n konfiguratu (Proxmox nodoan root gisa exekutatu)
# pfSense-ren kontsolan idazten du (qm sendkey 105) eta konfigurazio-scripta nodotik hartzen du.
VM=105
D=$(mktemp -d); cd "$D" || exit 1
B=https://raw.githubusercontent.com/Lukennnn/3.-taldea---2.-erronka/main/dokumentazioa/vpn
curl -sfLo pf-vpn.php "$B/pfsense-vpn-ipsec.php" || { echo "ERROREA: ezin da scripta deskargatu"; exit 1; }

read -rsp "VPN erabiltzaileen pasahitza (asier, luken, enol): " PW; echo
[ ${#PW} -ge 6 ] || { echo "Pasahitzak gutxienez 6 karaktere"; exit 1; }
printf '%s' "$PW" > pw.txt; unset PW

# HTTP zerbitzari txikia: pfSense-k fitxategiak hartu (GET) eta emaitzak bidali (PUT)
python3 - <<'EOF' &
import http.server, os
class H(http.server.SimpleHTTPRequestHandler):
    def do_PUT(self):
        n = int(self.headers['Content-Length'])
        open(os.path.basename(self.path), 'wb').write(self.rfile.read(n))
        self.send_response(200); self.end_headers()
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('192.168.71.215', 8099), H).serve_forever()
EOF
SRV=$!
trap 'kill $SRV 2>/dev/null; rm -rf "$D"' EXIT
sleep 1

idatzi() {  # testua pfSense-ren kontsolan idatzi (US teklatua)
  local s="$1" c k i
  for ((i=0; i<${#s}; i++)); do
    c="${s:i:1}"
    case "$c" in
      ' ') k=spc ;; '-') k=minus ;; '/') k=slash ;; '.') k=dot ;; ';') k=semicolon ;;
      ':') k=shift-semicolon ;; '>') k=shift-dot ;; '&') k=shift-7 ;; '_') k=shift-minus ;;
      [A-Z]) k="shift-${c,,}" ;; *) k="$c" ;;
    esac
    qm sendkey $VM "$k"
  done
  qm sendkey $VM ret
}

echo "pfSense-ren kontsolan idazten..."
idatzi "8"; sleep 3
idatzi "fetch -qo /tmp/v.php http://192.168.71.215:8099/pf-vpn.php"; sleep 3
idatzi "php /tmp/v.php > /tmp/v.log 2>&1; curl -sT /tmp/v.log http://192.168.71.215:8099/v.log; curl -sT /tmp/vpn-ca.crt http://192.168.71.215:8099/vpn-ca.crt; rm -f /tmp/v.php /tmp/v.log"

for i in $(seq 1 90); do [ -s v.log ] && break; sleep 2; done
rm -f pw.txt
idatzi "exit"
if [ -s v.log ]; then
  cat v.log
  [ -s vpn-ca.crt ] && cp vpn-ca.crt /root/vpn-ca.crt && echo "CA: /root/vpn-ca.crt"
else
  echo "ERROREA: pfSense-k ez du erantzunik bidali (begiratu VM 105 kontsola)"
fi
