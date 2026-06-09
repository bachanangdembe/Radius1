<?php
namespace App\Http\Controllers\Ucp\Auth;
use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class LoginController extends Controller
{
    public function create()
    {
        if (Auth::guard('radius-user')->check()) {
            return redirect()->route('ucp.dashboard');
        }
        return view('ucp.auth.login');
    }

    public function store(Request $request)
    {
        $credentials = $request->validate([
            'username' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        if (Auth::guard('radius-user')->attempt([
            'username' => $credentials['username'],
            'password' => $credentials['password'],
            'enableuser' => true,
        ], $request->boolean('remember'))) {
            $request->session()->regenerate();
            $user = Auth::guard('radius-user')->user();
            $name = $user->firstname ?: __('messages.user');
            $h = (int)now()->format('H');
            $greeting = $h < 12 ? __('messages.good_morning') : ($h < 17 ? __('messages.good_afternoon') : __('messages.good_evening'));
            $request->session()->flash('greeting', __('messages.hello') . ', ' . $name . '! ' . $greeting . '.');
            return redirect()->intended('/ucp/dashboard');
        }

        return back()->withErrors([
            'username' => trans('auth.failed'),
        ])->onlyInput('username');
    }

    public function destroy(Request $request)
    {
        Auth::guard('radius-user')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        return redirect('/ucp/login');
    }
}
