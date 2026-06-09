<?php

namespace App\Http\Controllers\Ucp\Auth;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class ForgotPasswordController extends Controller
{
    public function create()
    {
        return view('ucp.auth.forgot-password');
    }

    public function store(Request $request)
    {
        $request->validate([
            'username' => 'required|string',
            'mobile' => 'required|string',
            'password' => 'required|string|min:4|confirmed',
        ]);

        $user = User::where('username', $request->username)->first();

        if (!$user) {
            return back()->withErrors(['username' => __('messages.user_not_found')])->withInput();
        }

        if ($user->mobile != $request->mobile) {
            return back()->withErrors(['mobile' => __('messages.mobile_mismatch')])->withInput();
        }

        $user->password = Hash::make($request->password);
        $user->save();

        return redirect()->route('ucp.login')->with('success', __('messages.password_reset_success'));
    }
}
