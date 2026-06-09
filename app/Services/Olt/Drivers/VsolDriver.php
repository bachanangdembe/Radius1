<?php

namespace App\Services\Olt\Drivers;

class VsolDriver extends BaseSnmpDriver
{
    // VSOL OLT OIDs (VSOL OLT series)
    protected function getOntListOid(): string { return '.1.3.6.1.4.1.17713.21.1.2.3.1'; }
    protected function getOntStatusOid(): string { return '.1.3.6.1.4.1.17713.21.1.2.3.1.2'; }
    protected function getRebootOid(): string { return '.1.3.6.1.4.1.17713.21.1.2.3.1.6'; }
    protected function getSignalOid(): string { return '.1.3.6.1.4.1.17713.21.1.2.3.1.5'; }
}
