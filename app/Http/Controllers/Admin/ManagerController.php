<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Manager;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class ManagerController extends Controller
{
    public function index(Request $request)
    {
        $query = Manager::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('managername', 'like', "%{$request->search}%")
                  ->orWhere('firstname', 'like', "%{$request->search}%")
                  ->orWhere('lastname', 'like', "%{$request->search}%")
                  ->orWhere('email', 'like', "%{$request->search}%");
            });
        }
        $managers = $query->orderBy('managername')->paginate(20)->withQueryString();
        return view('admin.managers.index', compact('managers'));
    }

    public function create()
    {
        return view('admin.managers.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'managername' => 'required|string|max:32|unique:rm_managers,managername',
            'password' => 'required|string|max:255',
            'firstname' => 'nullable|string|max:64',
            'lastname' => 'nullable|string|max:64',
            'company' => 'nullable|string|max:128',
            'email' => 'nullable|email|max:64',
            'phone' => 'nullable|string|max:32',
            'mobile' => 'nullable|string|max:32',
            'address' => 'nullable|string',
            'city' => 'nullable|string|max:64',
            'zip' => 'nullable|string|max:16',
            'country' => 'nullable|string|max:64',
            'state' => 'nullable|string|max:64',
            'vatid' => 'nullable|string|max:32',
            'balance' => 'nullable|numeric',
            'comment' => 'nullable|string',
            'enable' => 'boolean',
            'language' => 'nullable|string|max:16',
            'list_users' => 'boolean',
            'register_users' => 'boolean',
            'edit_users' => 'boolean',
            'delete_users' => 'boolean',
            'access_all_users' => 'boolean',
            'edit_privileged_user_data' => 'boolean',
            'edit_mac_address' => 'boolean',
            'list_online_users' => 'boolean',
            'disconnect_users' => 'boolean',
            'list_services' => 'boolean',
            'register_services' => 'boolean',
            'edit_services' => 'boolean',
            'delete_services' => 'boolean',
            'maintain_aps' => 'boolean',
            'card_system_ias' => 'boolean',
            'access_invoices' => 'boolean',
            'access_all_invoices' => 'boolean',
            'edit_invoices' => 'boolean',
            'enable_canceling_invoices' => 'boolean',
            'billing_functions' => 'boolean',
            'allow_negative_balance' => 'boolean',
            'allow_discount_prices' => 'boolean',
            'list_managers' => 'boolean',
            'register_managers' => 'boolean',
            'edit_managers' => 'boolean',
            'delete_managers' => 'boolean',
            'overall_traffic_report' => 'boolean',
            'connection_report' => 'boolean',
            'accounting_summary' => 'boolean',
            'payment_type' => 'nullable|string|max:32',
        ]);

        $validated['password'] = Hash::make($validated['password']);
        $manager = Manager::create($validated);
        return redirect()->route('admin.managers.index')->with('success', "Manager {$manager->managername} created.");
    }

    public function show($id)
    {
        $manager = Manager::withCount('users', 'invoices')->findOrFail($id);
        return view('admin.managers.show', compact('manager'));
    }

    public function edit($id)
    {
        $manager = Manager::findOrFail($id);
        return view('admin.managers.edit', compact('manager'));
    }

    public function update(Request $request, $id)
    {
        $manager = Manager::findOrFail($id);
        $validated = $request->validate([
            'firstname' => 'nullable|string|max:64',
            'lastname' => 'nullable|string|max:64',
            'company' => 'nullable|string|max:128',
            'email' => 'nullable|email|max:64',
            'phone' => 'nullable|string|max:32',
            'mobile' => 'nullable|string|max:32',
            'address' => 'nullable|string',
            'city' => 'nullable|string|max:64',
            'zip' => 'nullable|string|max:16',
            'country' => 'nullable|string|max:64',
            'state' => 'nullable|string|max:64',
            'vatid' => 'nullable|string|max:32',
            'balance' => 'nullable|numeric',
            'comment' => 'nullable|string',
            'enable' => 'boolean',
            'language' => 'nullable|string|max:16',
            'list_users' => 'boolean',
            'register_users' => 'boolean',
            'edit_users' => 'boolean',
            'delete_users' => 'boolean',
            'access_all_users' => 'boolean',
            'edit_privileged_user_data' => 'boolean',
            'edit_mac_address' => 'boolean',
            'list_online_users' => 'boolean',
            'disconnect_users' => 'boolean',
            'list_services' => 'boolean',
            'register_services' => 'boolean',
            'edit_services' => 'boolean',
            'delete_services' => 'boolean',
            'maintain_aps' => 'boolean',
            'card_system_ias' => 'boolean',
            'access_invoices' => 'boolean',
            'access_all_invoices' => 'boolean',
            'edit_invoices' => 'boolean',
            'enable_canceling_invoices' => 'boolean',
            'billing_functions' => 'boolean',
            'allow_negative_balance' => 'boolean',
            'allow_discount_prices' => 'boolean',
            'list_managers' => 'boolean',
            'register_managers' => 'boolean',
            'edit_managers' => 'boolean',
            'delete_managers' => 'boolean',
            'overall_traffic_report' => 'boolean',
            'connection_report' => 'boolean',
            'accounting_summary' => 'boolean',
            'payment_type' => 'nullable|string|max:32',
        ]);

        if ($request->filled('password')) {
            $request->validate(['password' => 'string|max:255']);
            $validated['password'] = Hash::make($request->password);
        }

        $manager->update($validated);
        return redirect()->route('admin.managers.index')->with('success', "Manager {$manager->managername} updated.");
    }

    public function destroy($id)
    {
        $manager = Manager::findOrFail($id);
        $manager->delete();
        return redirect()->route('admin.managers.index')->with('success', "Manager {$manager->managername} deleted.");
    }
}
