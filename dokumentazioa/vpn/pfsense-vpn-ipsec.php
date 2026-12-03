<?php
// pfSense: telelanerako VPNa (IPsec IKEv2, EAP-MSCHAPv2 erabiltzaile/pasahitzarekin)
// Windows-eko VPN bezero integratuarekin erabiltzeko (ez da ezer instalatu behar).
// Proxmox nodotik exekutatzen da (vpn.sh): pasahitza nodoko zerbitzari txikitik hartzen du.
require_once("config.inc");
require_once("certs.inc");
require_once("ipsec.inc");
require_once("vpn.inc");
require_once("filter.inc");
require_once("util.inc");

global $config;
$config = parse_config(true);
$NODE = 'http://192.168.71.215:8099';
$WANIP = '192.168.71.240';
$PUBIP = '212.81.192.58';
$POOL = '10.10.30.0';
$DESC = 'Telelana VPN (IKEv2)';

foreach (($config['ipsec']['phase1'] ?? []) as $p) {
    if (($p['descr'] ?? '') == $DESC) { echo "VPNa badago lehendik.\n"; exit(0); }
}
$pw = trim(@file_get_contents("$NODE/pw.txt"));
if (strlen($pw) < 6) { echo "ERROREA: pasahitza ez da jaso.\n"; exit(1); }

// 1. CA eta zerbitzariaren ziurtagiria
$ca = ['refid' => uniqid(), 'descr' => 'VPN-CA (3taldea)', 'trust' => 'enabled'];
if (!ca_create($ca, 2048, 3650, ['commonName' => 'VPN-CA 3taldea', 'organizationName' => '3taldea', 'countryName' => 'ES'], 'sha256')) {
    echo "ERROREA: CA\n"; exit(1);
}
$config['ca'][] = $ca;

$srv = ['refid' => uniqid(), 'descr' => 'VPN zerbitzaria'];
$dn = ['commonName' => $WANIP, 'organizationName' => '3taldea', 'countryName' => 'ES',
       'subjectAltName' => "IP:$WANIP,IP:$PUBIP"];
if (!cert_create($srv, $ca['refid'], 2048, 3650, $dn, 'server', 'sha256')) {
    echo "ERROREA: zerbitzariaren ziurtagiria\n"; exit(1);
}
$config['cert'][] = $srv;

// 2. Mobile clients (bezeroei IPak 10.10.30.0/24 tartetik)
$config['ipsec']['client'] = [
    'enable' => true, 'user_source' => 'system', 'group_source' => 'none',
    'pool_address' => $POOL, 'pool_netbits' => '24',
];

// 3. Phase 1 (IKEv2, EAP-MSCHAPv2)
$ikeid = 1;
foreach (($config['ipsec']['phase1'] ?? []) as $p) { $ikeid = max($ikeid, intval($p['ikeid']) + 1); }
$enc = function ($hash, $dh) {
    return ['encryption-algorithm' => ['name' => 'aes', 'keylen' => '256'],
            'hash-algorithm' => $hash, 'prf-algorithm' => $hash, 'dhgroup' => $dh];
};
$config['ipsec']['phase1'][] = [
    'ikeid' => $ikeid, 'iketype' => 'ikev2', 'interface' => 'wan', 'remote-gateway' => '',
    'protocol' => 'inet', 'mobile' => true,
    'myid_type' => 'myaddress', 'myid_data' => '', 'peerid_type' => 'any', 'peerid_data' => '',
    'encryption' => ['item' => [$enc('sha256', '14'), $enc('sha1', '2')]],
    'lifetime' => '28800', 'rekey_time' => '', 'reauth_time' => '', 'rand_time' => '',
    'pre-shared-key' => '', 'certref' => $srv['refid'], 'caref' => $ca['refid'],
    'authentication_method' => 'eap-mschapv2', 'descr' => $DESC,
    'nat_traversal' => 'on', 'mobike' => 'on', 'dpd_delay' => '10', 'dpd_maxfail' => '5',
];

// 4. Phase 2: bezeroek 192.168.71.0/24 sarea (Proxmox .215 eta .216) ikusten dute
$config['ipsec']['phase2'][] = [
    'ikeid' => $ikeid, 'uniqid' => uniqid(), 'mode' => 'tunnel', 'reqid' => ipsec_new_reqid(),
    'localid' => ['type' => 'network', 'address' => '192.168.71.0', 'netbits' => '24'],
    'protocol' => 'esp',
    'encryption-algorithm-option' => [['name' => 'aes', 'keylen' => '256'], ['name' => 'aes', 'keylen' => '128']],
    'hash-algorithm-option' => ['hmac_sha256', 'hmac_sha1'],
    'pfsgroup' => '0', 'lifetime' => '3600', 'descr' => 'Proxmox sarea', 'mobile' => true,
];

// 5. Erabiltzaileak (EAP): asier, luken, enol
foreach (['asier', 'luken', 'enol'] as $u) {
    $config['ipsec']['mobilekey'][] = ['ident' => $u, 'type' => 'EAP', 'pre-shared-key' => $pw];
}

// 6. Suebakia: IPsec bezeroak sartzen utzi + NAT irteera WAN-etik (zerbitzariek .240-ri erantzuteko)
$config['filter']['rule'][] = [
    'type' => 'pass', 'interface' => 'enc0', 'ipprotocol' => 'inet',
    'source' => ['address' => "$POOL/24"], 'destination' => ['any' => ''],
    'descr' => 'VPN bezeroak', 'tracker' => (string)time(),
];
if (($config['nat']['outbound']['mode'] ?? 'automatic') == 'automatic') {
    $config['nat']['outbound']['mode'] = 'hybrid';
}
$config['nat']['outbound']['rule'][] = [
    'source' => ['network' => "$POOL/24"], 'sourceport' => '', 'destination' => ['any' => ''],
    'interface' => 'wan', 'ipprotocol' => 'inet', 'target' => '', 'targetip' => '', 'targetip_subnet' => '',
    'poolopts' => '', 'descr' => 'VPN bezeroak -> WAN',
];

write_config("Telelanerako VPNa: IPsec IKEv2 EAP-MSCHAPv2 (asier, luken, enol)");
ipsec_configure();
filter_configure();
echo "APPLY OK\n";

// CA-a nodora bidali (bezeroek konfiantzazko gisa inportatzeko)
$pem = base64_decode($ca['crt']);
file_put_contents('/tmp/vpn-ca.crt', $pem);
echo "CA SHA1: " . strtoupper(openssl_x509_fingerprint($pem, 'sha1')) . "\n";
$der = base64_decode(preg_replace('/-----[^-]+-----|\s/', '', $pem));
foreach (str_split(bin2hex($der), 64) as $i => $l) {
    printf("%02d %s %s\n", $i, $l, substr(md5($l), 0, 4));
}
