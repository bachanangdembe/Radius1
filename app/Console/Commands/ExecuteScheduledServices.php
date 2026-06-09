<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\ScheduledService;
use App\Models\User;
use App\Services\RadiusSyncService;

class ExecuteScheduledServices extends Command
{
    protected $signature = 'radius:execute-scheduled';
    protected $description = 'Execute approved scheduled service changes';

    public function handle(RadiusSyncService $radiusSync)
    {
        $now = now();
        $executed = 0;

        ScheduledService::where('status', 'approved')
            ->where('scheduled_to', '<=', $now)
            ->chunk(50, function ($services) use ($radiusSync, &$executed) {
                foreach ($services as $scheduled) {
                    $user = User::where('username', $scheduled->username)->first();
                    if (!$user) {
                        $scheduled->status = 'cancelled';
                        $scheduled->save();
                        $this->warn("User {$scheduled->username} not found, cancelled #{$scheduled->id}");
                        continue;
                    }

                    $user->service = $scheduled->new_service;
                    $user->save();
                    $radiusSync->syncUser($user);

                    $scheduled->status = 'executed';
                    $scheduled->save();
                    $executed++;
                    $this->info("Executed #{$scheduled->id}: {$scheduled->username} -> {$scheduled->new_service}");
                }
            });

        $this->info("Done. Executed: {$executed}");
    }
}
