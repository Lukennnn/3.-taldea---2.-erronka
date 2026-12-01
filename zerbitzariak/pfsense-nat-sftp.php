<?php
// pfSense: SFTP port forward (WAN:22 -> 192.168.1.22:22)
require_once("config.inc");
require_once("filter.inc");
require_once("util.inc");

$config = parse_config(true);
echo "pfSense sshd: " . (isset($config['system']['ssh']['enable']) ? 'GAITUTA (22 erabilita!)' : 'ez') . "\n";
if (isset($config['system']['ssh']['enable'])) { echo "Ez da ezer aldatu.\n"; exit(1); }

foreach (($config['nat']['rule'] ?? []) as $r) {
    if (($r['descr'] ?? '') == 'Intranet SFTP') { echo "Araua badago lehendik.\n"; exit(0); }
}

$config['nat']['rule'][] = [
    'source' => ['any' => ''],
    'destination' => ['network' => 'wanip', 'port' => '22'],
    'ipprotocol' => 'inet',
    'protocol' => 'tcp',
    'target' => '192.168.1.22',
    'local-port' => '22',
    'interface' => 'wan',
    'descr' => 'Intranet SFTP',
    'associated-rule-id' => 'pass',
];
write_config("Intranet SFTP port forward (WAN 22 -> 192.168.1.22:22)");
filter_configure();
echo "APPLY OK\n";
