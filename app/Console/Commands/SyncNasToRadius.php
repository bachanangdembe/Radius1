<?php

namespace App\Console\Commands;

use App\Models\Nas;
use App\Models\Olt;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class SyncNasToRadius extends Command
{
    protected $signature = 'radius:sync-nas';
    protected $description = 'Sync rm_nas and rm_olts into the FreeRADIUS nas table';

    public function handle()
    {
        $this->info('Syncing NAS devices to FreeRADIUS nas table...');

        DB::table('nas')->truncate();

        $count = 0;
        foreach (Nas::all() as $nas) {
            DB::table('nas')->insert([
                'nasname' => $nas->nasipaddress ?: $nas->nasname,
                'shortname' => $nas->nasname,
                'type' => $nas->type ?? 'Mikrotik',
                'secret' => $nas->secret ?? 'testing123',
                'description' => $nas->description ?? $nas->nasname,
                'community' => $nas->community,
            ]);
            $count++;
        }

        foreach (Olt::where('enable', true)->get() as $olt) {
            DB::table('nas')->insert([
                'nasname' => $olt->ip,
                'shortname' => $olt->name,
                'type' => 'Other',
                'secret' => $olt->snmp_community ?? 'public',
                'description' => $olt->description ?? $olt->name,
                'community' => $olt->snmp_community,
            ]);
            $count++;
        }

        $this->info("Synced {$count} devices to nas table.");
        return Command::SUCCESS;
    }
}
