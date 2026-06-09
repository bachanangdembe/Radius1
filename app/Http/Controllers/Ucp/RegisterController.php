<?php
namespace App\Http\Controllers\Ucp;
use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class RegisterController extends Controller
{
    public function create()
    {
        return view('ucp.register');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'username' => ['required', 'string', 'max:32', Rule::unique('rm_users', 'username')],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
            'firstname' => ['required', 'string', 'max:64'],
            'lastname' => ['required', 'string', 'max:64'],
            'email' => ['required', 'string', 'email', 'max:64', Rule::unique('rm_users', 'email')],
            'phone' => ['required', 'string', 'max:32'],
            'address' => ['nullable', 'string', 'max:255'],
            'city' => ['nullable', 'string', 'max:64'],
            'state' => ['nullable', 'string', 'max:64'],
            'zip' => ['nullable', 'string', 'max:16'],
            'terms' => ['accepted'],
        ]);

        $user = new User;
        $user->username = $validated['username'];
        $user->password = Hash::make($validated['password']);
        $user->firstname = $validated['firstname'];
        $user->lastname = $validated['lastname'];
        $user->email = $validated['email'];
        $user->phone = $validated['phone'];
        $user->address = $validated['address'] ?? null;
        $user->city = $validated['city'] ?? null;
        $user->state = $validated['state'] ?? null;
        $user->zip = $validated['zip'] ?? null;
        $user->enableuser = false;
        $user->deposit = 0;
        $user->groupname = 'users';
        $user->save();

        return redirect()->route('ucp.login')
            ->with('success', 'Registration successful. Please wait for admin activation.');
    }
}
