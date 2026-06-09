<?php

namespace App\Services;

use App\Models\Olt;
use App\Services\Olt\Contracts\OltDriverInterface;
use App\Services\Olt\Drivers\VsolDriver;
use App\Services\Olt\Drivers\BdcomDriver;
use App\Services\Olt\Drivers\HsgqDriver;
use App\Services\Olt\Drivers\HuaweiDriver;

class OltService
{
    private array $drivers = [];

    public function driver(Olt $olt): OltDriverInterface
    {
        $key = $olt->id;
        if (!isset($this->drivers[$key])) {
            $this->drivers[$key] = match ($olt->vendor) {
                'vsol'   => new VsolDriver,
                'bdcom'  => new BdcomDriver,
                'hsgq'   => new HsgqDriver,
                'huawei' => new HuaweiDriver,
                default  => throw new \InvalidArgumentException("Unsupported vendor: {$olt->vendor}"),
            };
        }
        return $this->drivers[$key];
    }

    public function connect(Olt $olt): bool
    {
        return $this->driver($olt)->connect($olt);
    }

    public function disconnect(Olt $olt): void
    {
        $this->driver($olt)->disconnect();
    }

    public function getOntList(Olt $olt): array
    {
        $driver = $this->driver($olt);
        $driver->connect($olt);
        $result = $driver->getOntList();
        $driver->disconnect();
        return $result;
    }

    public function getOntStatus(Olt $olt, string $interface): array
    {
        $driver = $this->driver($olt);
        $driver->connect($olt);
        $result = $driver->getOntStatus($interface);
        $driver->disconnect();
        return $result;
    }

    public function rebootOnt(Olt $olt, string $interface): bool
    {
        $driver = $this->driver($olt);
        $driver->connect($olt);
        $result = $driver->rebootOnt($interface);
        $driver->disconnect();
        return $result;
    }

    public function getSignalLevels(Olt $olt): array
    {
        $driver = $this->driver($olt);
        $driver->connect($olt);
        $result = $driver->getSignalLevels();
        $driver->disconnect();
        return $result;
    }
}
