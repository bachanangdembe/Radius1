<?php

namespace App\Services\Olt\Drivers;

class BdcomDriver extends BaseSnmpDriver
{
    // BDCOM OLT OIDs (BDCOM GPON/EPON series)
    protected function getOntListOid(): string { return '.1.3.6.1.4.1.332.1.1.2.1.1'; }
    protected function getOntStatusOid(): string { return '.1.3.6.1.4.1.332.1.1.2.1.1.2'; }
    protected function getRebootOid(): string { return '.1.3.6.1.4.1.332.1.1.2.1.1.6'; }
    protected function getSignalOid(): string { return '.1.3.6.1.4.1.332.1.1.2.1.1.5'; }
}
