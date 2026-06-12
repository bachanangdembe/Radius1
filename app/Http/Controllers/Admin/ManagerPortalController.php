<?php
namespace App\Http\Controllers\Admin;
use App\Http\Controllers\Controller;
use App\Models\Manager;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;

class ManagerPortalController extends Controller
{
    public function dashboard()
    {
        $manager = Auth::guard('manager')->user();
        return view('admin.manager-portal.dashboard', compact('manager'));
    }

    public function topup(Request $request)
    {
        $request->validate([
            'amount' => 'required|numeric|min:1',
            'payment_method' => 'required|string',
            'receipt' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:2048',
        ]);

        $manager = Auth::guard('manager')->user();
        $transaction = new ManagerTransaction();
        $transaction->managername = $manager->managername;
        $transaction->amount = $request->amount;
        $transaction->payment_method = $request->payment_method;
        $transaction->status = 'pending';
        
        if ($request->hasFile('receipt')) {
            $path = $request->file('receipt')->store('receipts', 'public');
            $transaction->receipt_path = $path;
        }
        
        $transaction->transaction_date = now();
        $transaction->save();

        $invNumber = 'INV-' . date('Ymd') . '-' . str_pad(mt_rand(1, 9999), 4, '0', STR_PAD_LEFT);
        Invoice::create([
            'inv_number' => $invNumber,
            'inv_date' => now(),
            'managername' => $manager->managername,
            'description' => "Deposit - {$request->payment_method}",
            'price_net' => $request->amount,
            'price_gross' => $request->amount,
            'vat' => 0,
            'vat_percent' => 0,
            'paymode' => 'deposit',
            'inv_type' => 'Deposit',
            'paid' => false,
            'gw_transaction_id' => $transaction->id,
        ]);

        return redirect()->route('admin.manager-portal.dashboard')
            ->with('success', 'Top-up request submitted. Awaiting approval.');
    }

    public function profile()
    {
        $manager = Auth::guard('manager')->user();
        return view('admin.manager-portal.profile', compact('manager'));
    }

    public function updateProfile(Request $request)
    {
        $manager = Auth::guard('manager')->user();
        $validated = $request->validate([
            'firstname' => 'nullable|string|max:64',
            'lastname' => 'nullable|string|max:64',
            'email' => 'nullable|email|max:64',
            'phone' => 'nullable|string|max:32',
            'mobile' => 'nullable|string|max:32',
            'address' => 'nullable|string',
            'city' => 'nullable|string|max:64',
            'company' => 'nullable|string|max:128',
            'zip' => 'nullable|string|max:16',
            'country' => 'nullable|string|max:64',
            'vatid' => 'nullable|string|max:32',
            'photo' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:2048',
        ]);

        if ($request->hasFile('photo')) {
            if ($manager->photo) {
                Storage::disk('public')->delete($manager->photo);
            }
            $path = $request->file('photo')->store('manager-photos', 'public');
            $validated['photo'] = $path;
        }

        $manager->update($validated);
        return redirect()->route('admin.manager-portal.profile')
            ->with('success', 'Profile updated.');
    }
}
