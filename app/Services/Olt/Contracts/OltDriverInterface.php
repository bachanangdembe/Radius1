<?php

namespace App\Services\Olt\Contracts;

use App\Models\Olt;

interface OltDriverInterface
{
    public function connect(Olt $olt): bool;
    public function disconnect(): void;
    public function getOntList(): array;
    public function getOntStatus(string $interface): array;
    public function rebootOnt(string $interface): bool;
    public function provisionOnt(string $interface, array $params): bool;
    public function deprovisionOnt(string $interface): bool;
    public function getSignalLevels(): array;
    public function isConnected(): bool;
}
