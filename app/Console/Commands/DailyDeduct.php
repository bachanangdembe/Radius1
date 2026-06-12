<?php

namespace App\Console\Commands;

use App\Models\User;
use App\Models\Invoice;
use Illuminate\Console\Command;

class DailyDeduct extends Command
{
    protected $signature = 'radius:daily-deduct';
    protected $description = 'Auto-deduct daily balance from users with insufficient funds';

    public function handle()
    {
        $users = User::where('deposit', '>', 0)
            ->whereHas('servicePlan', function ($q) {
                $q->where('expiration_limit', '>', 0)
                  ->where('price_gross', '>', 0);
            })
            ->where(function ($q) {
                $q->where('expiration', '<=', now())
                  ->orWhereNull('expiration');
            })
            ->get();

        $processed = 0;

        foreach ($users as $user) {
            $service = $user->servicePlan;
            $planDays = (int)$service->expiration_limit * 30;
            $dailyRate = $service->price_gross / $planDays;

            if ($user->deposit < $dailyRate) {
                continue;
            }

            $user->decrement('deposit', $dailyRate);

            if ($user->graced_at) {
                $user->graced_at = null;
            }

            $base = $user->expiration && $user->expiration > now() ? $user->expiration : now();
            $user->expiration = $base->copy()->addDay()->setTime((int)now()->format('H'), (int)now()->format('i'), (int)now()->format('s'));
            $user->enableuser = true;
            $user->save();

            $invNumber = 'INV-' . date('Ymd') . '-' . str_pad(mt_rand(1, 9999), 4, '0', STR_PAD_LEFT);
            Invoice::create([
                'inv_number' => $invNumber,
                'inv_date' => now(),
                'username' => $user->username,
                'managername' => $user->owner ?? 'system',
                'description' => "Daily auto-deduct - {$service->srvname}",
                'price_net' => $dailyRate,
                'price_gross' => $dailyRate,
                'vat' => 0,
                'vat_percent' => 0,
                'paymode' => 'auto',
                'inv_type' => 'Auto Deduct',
                'paid' => true,
                'payment_completed_on' => now(),
                'days_added' => 1,
                'new_expiration' => $user->expiration,
                'fullname' => trim(($user->firstname ?? '') . ' ' . ($user->lastname ?? '')),
                'address' => $user->address ?? null,
                'city' => $user->city ?? null,
                'state' => $user->state ?? null,
                'zip' => $user->zip ?? null,
                'country' => $user->country ?? null,
            ]);

            $processed++;
        }

        $this->info("Daily deduct processed for {$processed} users.");
    }
}
