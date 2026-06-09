<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\User;
use App\Models\Setting;
use App\Services\RadiusSyncService;
use Carbon\Carbon;

class CheckExpiredAccounts extends Command
{
    protected $signature = 'radius:check-expired';
    protected $description = 'Suspend expired accounts and accounts with insufficient balance';

    public function handle(RadiusSyncService $radiusSync)
    {
        $now = Carbon::today();
        $graceDays = (int) Setting::where('setting', 'grace_period')->value('value');
        $graceDate = Carbon::today()->subDays($graceDays);
        $expiredCount = 0;
        $balanceCount = 0;
        $renewedCount = 0;

        User::where('enableuser', true)
            ->whereNotNull('expiration')
            ->where('expiration', '<', $graceDate)
            ->chunk(100, function ($users) use ($radiusSync, &$expiredCount) {
                foreach ($users as $user) {
                    $user->enableuser = false;
                    $user->save();
                    $radiusSync->syncUser($user);
                    $expiredCount++;
                    $this->info("Suspended expired: {$user->username}");
                }
            });

        User::where('enableuser', true)
            ->where('deposit', '<=', 0)
            ->whereNotNull('expiration')
            ->where('expiration', '>=', $now)
            ->chunk(100, function ($users) use ($radiusSync, &$balanceCount) {
                foreach ($users as $user) {
                    $user->enableuser = false;
                    $user->save();
                    $radiusSync->syncUser($user);
                    $balanceCount++;
                    $this->info("Suspended (balance): {$user->username}");
                }
            });

        User::where('enableuser', false)
            ->whereNotNull('expiration')
            ->where('expiration', '>=', $now)
            ->where('deposit', '>', 0)
            ->chunk(100, function ($users) use ($radiusSync, &$renewedCount) {
                foreach ($users as $user) {
                    $user->enableuser = true;
                    $user->save();
                    $radiusSync->syncUser($user);
                    $renewedCount++;
                    $this->info("Re-enabled: {$user->username}");
                }
            });

        $this->info("Done. Expired: {$expiredCount}, Balance: {$balanceCount}, Renewed: {$renewedCount}");
    }
}
