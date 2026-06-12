<?php
namespace App\Http\Controllers;

use App\Models\RefillCard;
use App\Models\User;
use App\Models\Invoice;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class RedeemCardController extends Controller
{
    public function adminRedeem(Request $request, $userId)
    {
        $user = User::findOrFail($userId);
        return $this->redeem($request, $user, auth('manager')->user()->managername);
    }

    public function ucpRedeem(Request $request)
    {
        $user = Auth::guard('radius-user')->user();
        return $this->redeem($request, $user, 'UCP');
    }

    private function redeem(Request $request, $user, $managername)
    {
        $validated = $request->validate([
            'pin' => 'required|string|max:64',
            'password' => 'required|string|max:64',
        ]);

        $card = RefillCard::where('pin', $validated['pin'])
            ->where('password', $validated['password'])
            ->first();

        if (!$card) {
            return back()->with('error', 'Invalid PIN or password.');
        }
        if ($card->status !== 'active') {
            return back()->with('error', 'This card has already been used or is no longer active.');
        }
        if ($card->valid_till && now() > $card->valid_till) {
            return back()->with('error', 'This card has expired.');
        }

        $card->update([
            'status' => 'used',
            'activated_by' => $user->username,
            'activated_on' => now(),
        ]);

        $user->deposit += $card->gross_value;
        $user->save();

        $invNumber = 'INV-' . date('Ymd') . '-' . str_pad(mt_rand(1, 9999), 4, '0', STR_PAD_LEFT);
        Invoice::create([
            'inv_number' => $invNumber,
            'inv_date' => now(),
            'username' => $user->username,
            'managername' => $managername,
            'description' => "Refill Card - {$card->series} ({$card->pin})",
            'price_net' => $card->gross_value,
            'price_gross' => $card->gross_value,
            'vat' => 0,
            'vat_percent' => 0,
            'paymode' => 'card',
            'inv_type' => 'Redeem Card',
            'payment_completed_on' => now(),
            'paid' => true,
            'fullname' => trim(($user->firstname ?? '') . ' ' . ($user->lastname ?? '')),
            'address' => $user->address ?? null,
            'city' => $user->city ?? null,
            'state' => $user->state ?? null,
            'zip' => $user->zip ?? null,
            'country' => $user->country ?? null,
        ]);

        return back()->with('success', "Card {$card->pin} redeemed successfully. {$card->gross_value} credited to {$user->username}.");
    }
}
