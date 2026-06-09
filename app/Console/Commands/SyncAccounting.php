<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\Radacct;
use App\Models\ServicesHistory;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class SyncAccounting extends Command
{
    protected $signature = 'radius:sync-accounting';
    protected $description = 'Aggregate radacct data into rm_services_history';

    public function handle()
    {
        $synced = 0;

        Radacct::whereNotNull('acctstoptime')
            ->where('acctstoptime', '>=', now()->subDay())
            ->select(
                'username',
                DB::raw('SUM(acctinputoctets) as total_dl'),
                DB::raw('SUM(acctoutputoctets) as total_ul'),
                DB::raw('SUM(acctsessiontime) as online_time'),
                DB::raw('DATE(acctstoptime) as usage_date')
            )
            ->groupBy('username', DB::raw('DATE(acctstoptime)'))
            ->chunk(100, function ($rows) use (&$synced) {
                foreach ($rows as $row) {
                    $user = User::where('username', $row->username)->first();
                    if (!$user) continue;

                    ServicesHistory::updateOrCreate(
                        [
                            'username' => $row->username,
                            'srvname' => $user->service,
                            'from_date' => $row->usage_date,
                            'to_date' => $row->usage_date,
                        ],
                        [
                            'total_dl' => $row->total_dl,
                            'total_ul' => $row->total_ul,
                            'online_time' => $row->online_time,
                        ]
                    );
                    $synced++;
                }
            });

        $this->info("Done. Synced {$synced} records.");
    }
}
