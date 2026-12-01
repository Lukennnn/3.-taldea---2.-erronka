<?php
// pfSense: Intranet HTTPS port forward (WAN:443 -> 192.168.1.22:443)
// php pf-nat.php check  -> ez du ezer aldatzen, egoera erakusten du
// php pf-nat.php apply  -> NAT araua gehitzen du (lotutako "pass" arauarekin)
require_once("config.inc");
require_once("filter.inc");
require_once("util.inc");

$mode = $argv[1] ?? 'check';
$config = parse_config(true);
$wan = $config['interfaces']['wan'] ?? [];

echo "WAN ipaddr: " . ($wan['ipaddr'] ?? '?') . "\n";
echo "WAN blockpriv: " . (isset($wan['blockpriv']) ? 'BAI' : 'ez') . "\n";
echo "WAN blockbogons: " . (isset($wan['blockbogons']) ? 'BAI' : 'ez') . "\n";
echo "webgui port: " . ($config['system']['webgui']['port'] ?? '443 (lehenetsia)') . "\n";

$rules = $config['nat']['rule'] ?? [];
echo "NAT arauak: " . count($rules) . "\n";
foreach ($rules as $r) {
    echo " - " . ($r['descr'] ?? '') . " -> " . ($r['target'] ?? '') . ":" . ($r['local-port'] ?? '') . "\n";
    if (($r['descr'] ?? '') == 'Intranet HTTPS') { echo "Araua badago lehendik.\n"; exit(0); }
}

if ($mode != 'apply') { echo "CHECK amaituta (ez da ezer aldatu).\n"; exit(0); }

$config['nat']['rule'][] = [
    'source' => ['any' => ''],
    'destination' => ['network' => 'wanip', 'port' => '443'],
    'ipprotocol' => 'inet',
    'protocol' => 'tcp',
    'target' => '192.168.1.22',
    'local-port' => '443',
    'interface' => 'wan',
    'descr' => 'Intranet HTTPS',
    'associated-rule-id' => 'pass',
];
// WAN-a ikasgelako sare pribatuan dago: sare pribatuen blokeoa kendu, bestela ez da ezer iristen
unset($config['interfaces']['wan']['blockpriv']);
write_config("Intranet HTTPS port forward (WAN 443 -> 192.168.1.22:443) + WAN blockpriv off");
filter_configure();
echo "APPLY OK\n";
