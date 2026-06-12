<?php
namespace App\Http\Controllers\Ucp;
use App\Http\Controllers\Controller;
use App\Models\Invoice;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;


class ProfileController extends Controller
{
    public function index()
    {
        $user = Auth::guard('radius-user')->user();
        $invoices = Invoice::where('username', $user->username)
            ->orderBy('created_at', 'desc')->limit(2)->get();
        return view('ucp.profile', compact('user', 'invoices'));
    }

    public function update(Request $request)
    {
        $user = Auth::guard('radius-user')->user();

        if (!$user->edit_ucp_profile) {
            return back()->withErrors(['error' => 'You are not allowed to edit your profile.']);
        }

        $validated = $request->validate([
            'firstname' => 'nullable|string|max:64',
            'lastname' => 'nullable|string|max:64',
            'email' => 'nullable|email|max:64',
            'phone' => 'nullable|string|max:32',
            'mobile' => 'nullable|string|max:32',
            'address' => 'nullable|string',
            'city' => 'nullable|string|max:64',
        ]);
        $user->update($validated);
        return redirect()->route('ucp.profile')->with('success', 'Profile updated.');
    }

    public function changePassword(Request $request)
    {
        $user = Auth::guard('radius-user')->user();

        if (!$user->edit_ucp_password) {
            return back()->withErrors(['error' => 'You are not allowed to change your password.']);
        }

        $request->validate([
            'current_password' => 'required|string',
            'new_password' => 'required|string|min:6|confirmed',
        ]);

        $stored = $user->password;
        $valid = false;
        if (strlen($stored) === 60 && preg_match('/^\$2[ayb]\$/', $stored)) {
            $valid = password_verify($request->current_password, $stored);
        } elseif (preg_match('/^[0-9a-f]{32}$/i', $stored)) {
            $valid = md5($request->current_password) === $stored;
        } else {
            $valid = $stored === $request->current_password;
        }
        if (!$valid) {
            return back()->withErrors(['current_password' => 'Current password is incorrect.']);
        }

        $user->update(['password' => $request->new_password]);
        return redirect()->route('ucp.profile')->with('success', 'Password changed.');
    }
}
