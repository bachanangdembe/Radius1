<?php
namespace App\Http\Controllers\Admin\Auth;
use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class LoginController extends Controller
{
    public function create()
    {
        return view('admin.auth.login');
    }

    public function store(Request $request)
    {
        $credentials = $request->validate([
            'managername' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        if (Auth::guard('manager')->attempt([
            'managername' => $credentials['managername'],
            'password' => $credentials['password'],
            'enable' => true,
        ], $request->boolean('remember'))) {
            $request->session()->regenerate();
            $name = Auth::guard('manager')->user()->firstname ?: Auth::guard('manager')->user()->managername;
            $h = (int)now()->format('H');
            $greeting = $h < 12 ? __('messages.good_morning') : ($h < 17 ? __('messages.good_afternoon') : __('messages.good_evening'));
            $request->session()->flash('greeting', __('messages.hello') . ', ' . $name . '! ' . $greeting . '.');
            return redirect()->intended('/admin/dashboard');
        }

        return back()->withErrors([
            'managername' => trans('auth.failed'),
        ])->onlyInput('managername');
    }

    public function destroy(Request $request)
    {
        Auth::guard('manager')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        return redirect('/admin/login');
    }
}
