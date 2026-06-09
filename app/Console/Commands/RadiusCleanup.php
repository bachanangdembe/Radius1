<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class RadiusCleanup extends Command
{
    protected $signature = 'radius:cleanup';
    protected $description = 'Remove stale RADIUS entries for deleted users';

    public function handle()
    {
        $deletedRadcheck = DB::table('radcheck')
            ->leftJoin('rm_users', 'radcheck.username', '=', 'rm_users.username')
            ->whereNull('rm_users.username')
            ->delete();

        $deletedRadreply = DB::table('radreply')
            ->leftJoin('rm_users', 'radreply.username', '=', 'rm_users.username')
            ->whereNull('rm_users.username')
            ->delete();

        $deletedRadusergroup = DB::table('radusergroup')
            ->leftJoin('rm_users', 'radusergroup.username', '=', 'rm_users.username')
            ->whereNull('rm_users.username')
            ->delete();

        $this->info("Cleaned up: {$deletedRadcheck} radcheck, {$deletedRadreply} radreply, {$deletedRadusergroup} radusergroup");
    }
}
