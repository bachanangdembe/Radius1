<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AccessPoint;
use Illuminate\Http\Request;

class AccessPointController extends Controller
{
    public function index(Request $request)
    {
        $query = AccessPoint::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('apname', 'like', "%{$request->search}%")
                  ->orWhere('apipaddress', 'like', "%{$request->search}%");
            });
        }
        $accessPoints = $query->orderBy('apname')->paginate(20)->withQueryString();
        return view('admin.ap.index', compact('accessPoints'));
    }

    public function create()
    {
        return view('admin.ap.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'apname' => 'required|string|max:64|unique:rm_ap,apname',
            'apipaddress' => 'nullable|string|max:45',
            'accessmode' => 'nullable|string|max:16',
            'snmp_community' => 'nullable|string|max:64',
            'apiusername' => 'nullable|string|max:64',
            'apipassword' => 'nullable|string|max:64',
            'description' => 'nullable|string|max:255',
            'enable' => 'boolean',
        ]);

        $accessPoint = AccessPoint::create($validated);
        return redirect()->route('admin.ap.index')->with('success', "Access Point {$accessPoint->apname} created.");
    }

    public function show($id)
    {
        $accessPoint = AccessPoint::findOrFail($id);
        return view('admin.ap.show', compact('accessPoint'));
    }

    public function edit($id)
    {
        $accessPoint = AccessPoint::findOrFail($id);
        return view('admin.ap.edit', compact('accessPoint'));
    }

    public function update(Request $request, $id)
    {
        $accessPoint = AccessPoint::findOrFail($id);
        $validated = $request->validate([
            'apipaddress' => 'nullable|string|max:45',
            'accessmode' => 'nullable|string|max:16',
            'snmp_community' => 'nullable|string|max:64',
            'apiusername' => 'nullable|string|max:64',
            'apipassword' => 'nullable|string|max:64',
            'description' => 'nullable|string|max:255',
            'enable' => 'boolean',
        ]);

        if (!$request->filled('apipassword')) {
            unset($validated['apipassword']);
        }

        $accessPoint->update($validated);
        return redirect()->route('admin.ap.index')->with('success', "Access Point {$accessPoint->apname} updated.");
    }

    public function destroy($id)
    {
        $accessPoint = AccessPoint::findOrFail($id);
        $accessPoint->delete();
        return redirect()->route('admin.ap.index')->with('success', "Access Point {$accessPoint->apname} deleted.");
    }
}
