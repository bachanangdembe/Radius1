<?php
namespace App\Http\Controllers\Ucp;

use App\Http\Controllers\Controller;
use App\Models\Invoice;
use App\Models\User;
use App\Models\Setting;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class TopupController extends Controller
{
    public function useBalance()
    {
        $user = Auth::guard('radius-user')->user();
        $service = $user->servicePlan;

        if (!$service) {
            return back()->with('error', __('messages.no_service_assigned'));
        }

        $price = (float) $service->price_gross;
        if ($price <= 0) {
            return back()->with('error', __('messages.no_service_fee'));
        }

        if ($user->deposit < 0.01) {
            return back()->with('error', __('messages.insufficient_balance'));
        }

        $planDays = $service->expiration_limit > 0 ? (int)$service->expiration_limit * 30 : 30;
        $dailyRate = $price / $planDays;
        $daysToExtend = 0;

        if ($user->deposit >= $price) {
            $daysToExtend = $planDays;
            $deductAmount = $price;
            $description = "Service renewal - {$service->srvname}";
        } else {
            $daysToExtend = (int) floor($user->deposit / $dailyRate);
            if ($daysToExtend < 1) {
                return back()->with('error', __('messages.insufficient_balance') . ' (' . __('messages.balance') . ': ' . number_format($user->deposit, 2) . ', ' . __('messages.daily') . ': ' . number_format($dailyRate, 2) . ')');
            }
            $deductAmount = $dailyRate * $daysToExtend;
            $description = "Daily renewal ({$daysToExtend}d) - {$service->srvname}";
        }

        $user->decrement('deposit', $deductAmount);

        if ($service->expiration_limit > 0) {
            $base = $user->expiration && $user->expiration > now() ? $user->expiration : now();
            if ($user->graced_at) {
                $graceDays = (int) Setting::where('setting', 'grace_period')->value('value');
                $daysToExtend -= $graceDays;
                $user->graced_at = null;
            }
            if ($daysToExtend > 0) {
                $user->expiration = $base->copy()->addDays($daysToExtend)->setTime((int)now()->format('H'), (int)now()->format('i'), (int)now()->format('s'));
            }
            $user->enableuser = true;
        }
        $user->save();

        $invNumber = 'INV-' . date('Ymd') . '-' . str_pad(mt_rand(1, 9999), 4, '0', STR_PAD_LEFT);
        Invoice::create([
            'inv_number' => $invNumber,
            'inv_date' => now(),
            'username' => $user->username,
            'managername' => $user->owner ?? 'UCP',
            'description' => $description,
            'price_net' => $deductAmount,
            'price_gross' => $deductAmount,
            'vat' => 0,
            'vat_percent' => 0,
            'paymode' => 'balance',
            'inv_type' => 'Balance Usage',
            'paid' => true,
            'payment_completed_on' => now(),
            'new_expiration' => $user->expiration,
            'fullname' => trim(($user->firstname ?? '') . ' ' . ($user->lastname ?? '')),
            'address' => $user->address ?? null,
            'city' => $user->city ?? null,
            'state' => $user->state ?? null,
            'zip' => $user->zip ?? null,
            'country' => $user->country ?? null,
        ]);

        return back()->with('success', __('messages.service_renewed', ['days' => $daysToExtend]) . " Invoice #{$invNumber} generated.");
    }
}
