<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\BankSetting;
use Illuminate\Http\Request;

class BankSettingController extends Controller
{
    public function index(Request $request)
    {
        $query = BankSetting::query();
        if ($request->search) {
            $query->where('bank_name', 'like', "%{$request->search}%");
        }
        $bankSettings = $query->orderBy('created_at', 'desc')->paginate(20)->withQueryString();
        return view('admin.bank-settings.index', compact('bankSettings'));
    }

    public function create()
    {
        return view('admin.bank-settings.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'bank_name' => 'required|string|max:255',
            'account_name' => 'required|string|max:255',
            'account_number' => 'required|string|max:255',
            'branch' => 'nullable|string|max:255',
        ]);

        BankSetting::create($validated);

        return redirect()->route('admin.bank-settings.index')->with('success', 'Bank setting created successfully.');
    }

    public function show($id)
    {
        $bankSetting = BankSetting::findOrFail($id);
        return view('admin.bank-settings.show', compact('bankSetting'));
    }

    public function edit($id)
    {
        $bankSetting = BankSetting::findOrFail($id);
        return view('admin.bank-settings.edit', compact('bankSetting'));
    }

    public function update(Request $request, $id)
    {
        $bankSetting = BankSetting::findOrFail($id);
        $validated = $request->validate([
            'bank_name' => 'required|string|max:255',
            'account_name' => 'required|string|max:255',
            'account_number' => 'required|string|max:255',
            'branch' => 'nullable|string|max:255',
        ]);

        $bankSetting->update($validated);

        return redirect()->route('admin.bank-settings.index')->with('success', 'Bank setting updated successfully.');
    }

    public function destroy($id)
    {
        $bankSetting = BankSetting::findOrFail($id);
        $bankSetting->delete();

        return redirect()->route('admin.bank-settings.index')->with('success', 'Bank setting deleted successfully.');
    }
}
