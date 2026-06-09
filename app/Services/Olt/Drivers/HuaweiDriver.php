<?php

namespace App\Services\Olt\Drivers;

use App\Models\Olt;
use App\Services\Olt\Contracts\OltDriverInterface;
use phpseclib3\Net\SSH2;

class HuaweiDriver implements OltDriverInterface
{
    protected ?Olt $olt = null;
    protected ?SSH2 $ssh = null;
    protected bool $connected = false;

    public function connect(Olt $olt): bool
    {
        $this->olt = $olt;
        try {
            $this->ssh = new SSH2($olt->ip, $olt->ssh_port ?? 22);
            if (!$this->ssh->login($olt->username, $olt->password)) {
                $this->connected = false;
                return false;
            }
            $this->ssh->setTimeout(10);
            $this->ssh->exec('screen-length 0 temporary');
            $this->connected = true;
            return true;
        } catch (\Exception $e) {
            $this->connected = false;
            return false;
        }
    }

    public function disconnect(): void
    {
        if ($this->ssh) {
            $this->ssh->disconnect();
        }
        $this->ssh = null;
        $this->connected = false;
        $this->olt = null;
    }

    public function isConnected(): bool
    {
        return $this->connected;
    }

    protected function exec(string $cmd): string
    {
        if (!$this->ssh) return '';
        return $this->ssh->exec($cmd) ?? '';
    }

    public function getOntList(): array
    {
        $output = $this->exec('display ont info 0 0');
        $lines = explode("\n", $output);
        $list = [];
        foreach ($lines as $line) {
            if (preg_match('/(\d+\/\d+\/\d+)\s+(\S+)\s+(\S+)/', $line, $m)) {
                $list[] = [
                    'interface' => $m[1],
                    'sn' => $m[2],
                    'status' => $m[3],
                ];
            }
        }
        return $list;
    }

    public function getOntStatus(string $interface): array
    {
        $output = $this->exec("display ont info {$interface}");
        return [
            'interface' => $interface,
            'raw' => $output,
        ];
    }

    public function rebootOnt(string $interface): bool
    {
        $output = $this->exec("reset ont power {$interface}");
        return str_contains($output, 'success') || str_contains($output, 'Success');
    }

    public function provisionOnt(string $interface, array $params): bool
    {
        return false;
    }

    public function deprovisionOnt(string $interface): bool
    {
        $output = $this->exec("undo service-port port {$interface}");
        return !str_contains($output, 'Error');
    }

    public function getSignalLevels(): array
    {
        $output = $this->exec('display ont optical-info 0 0');
        $lines = explode("\n", $output);
        $levels = [];
        foreach ($lines as $line) {
            if (preg_match('/(\d+\/\d+\/\d+)\s+.*(-?\d+\.\d+).*(-?\d+\.\d+)/', $line, $m)) {
                $levels[] = [
                    'interface' => $m[1],
                    'rx_power' => $m[2],
                    'tx_power' => $m[3],
                ];
            }
        }
        return $levels;
    }
}
