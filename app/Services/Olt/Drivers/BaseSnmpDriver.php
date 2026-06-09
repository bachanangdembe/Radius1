<?php

namespace App\Services\Olt\Drivers;

use App\Models\Olt;
use App\Services\Olt\Contracts\OltDriverInterface;

abstract class BaseSnmpDriver implements OltDriverInterface
{
    protected ?Olt $olt = null;
    protected ?\SNMP $snmp = null;
    protected bool $connected = false;

    public function connect(Olt $olt): bool
    {
        $this->olt = $olt;
        try {
            $this->snmp = new \SNMP(
                $olt->snmp_version === 'v3' ? \SNMP::VERSION_3 : \SNMP::VERSION_2C,
                $olt->ip,
                $olt->snmp_community,
                $olt->port ?? 161
            );
            $this->snmp->quick_print = true;
            $this->snmp->valueretrieval = \SNMP::VALUE_LIBRARY;
            $this->snmp->exceptions_enabled = \SNMP::ERRNO_NOERROR;
            $this->connected = true;
            return true;
        } catch (\Exception $e) {
            $this->connected = false;
            return false;
        }
    }

    public function disconnect(): void
    {
        if ($this->snmp) {
            $this->snmp->close();
        }
        $this->snmp = null;
        $this->connected = false;
        $this->olt = null;
    }

    public function isConnected(): bool
    {
        return $this->connected;
    }

    protected function get(string $oid): mixed
    {
        if (!$this->snmp) return null;
        try {
            return $this->snmp->get($oid);
        } catch (\Exception $e) {
            return null;
        }
    }

    protected function walk(string $oid): array
    {
        if (!$this->snmp) return [];
        try {
            return $this->snmp->walk($oid);
        } catch (\Exception $e) {
            return [];
        }
    }

    protected function set(string $oid, string $type, $value): bool
    {
        if (!$this->snmp) return false;
        try {
            return $this->snmp->set($oid, $type, $value);
        } catch (\Exception $e) {
            return false;
        }
    }

    abstract protected function getOntListOid(): string;
    abstract protected function getOntStatusOid(): string;
    abstract protected function getRebootOid(): string;
    abstract protected function getSignalOid(): string;

    public function getOntList(): array
    {
        $results = $this->walk($this->getOntListOid());
        $list = [];
        foreach ($results as $oid => $value) {
            $list[] = [
                'oid' => $oid,
                'value' => trim($value),
                'interface' => basename($oid),
            ];
        }
        return $list;
    }

    public function getOntStatus(string $interface): array
    {
        $oid = $this->getOntStatusOid() . '.' . $interface;
        $value = $this->get($oid);
        return ['interface' => $interface, 'status' => trim($value ?? 'unknown')];
    }

    public function rebootOnt(string $interface): bool
    {
        return $this->set($this->getRebootOid() . '.' . $interface, 'i', 2);
    }

    public function provisionOnt(string $interface, array $params): bool
    {
        return false;
    }

    public function deprovisionOnt(string $interface): bool
    {
        return false;
    }

    public function getSignalLevels(): array
    {
        $results = $this->walk($this->getSignalOid());
        $levels = [];
        foreach ($results as $oid => $value) {
            $levels[] = [
                'oid' => $oid,
                'interface' => basename($oid),
                'value' => trim($value),
            ];
        }
        return $levels;
    }
}
