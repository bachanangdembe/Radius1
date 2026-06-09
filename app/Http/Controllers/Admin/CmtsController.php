<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Cmts;
use Illuminate\Http\Request;

class CmtsController extends Controller
{
    public function index(Request $request)
    {
        $query = Cmts::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('cmtsname', 'like', "%{$request->search}%")
                  ->orWhere('cmtsipaddress', 'like', "%{$request->search}%");
            });
        }
        $cmts = $query->orderBy('cmtsname')->paginate(20)->withQueryString();
        return view('admin.cmts.index', compact('cmts'));
    }

    public function create()
    {
        return view('admin.cmts.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'cmtsname' => 'required|string|max:64|unique:rm_cmts,cmtsname',
            'cmtsipaddress' => 'nullable|string|max:45',
            'snmp_community' => 'nullable|string|max:64',
            'description' => 'nullable|string|max:255',
        ]);

        $cmts = Cmts::create($validated);
        return redirect()->route('admin.cmts.index')->with('success', "CMTS {$cmts->cmtsname} created.");
    }

    public function show($id)
    {
        $cmts = Cmts::findOrFail($id);
        return view('admin.cmts.show', compact('cmts'));
    }

    public function edit($id)
    {
        $cmts = Cmts::findOrFail($id);
        return view('admin.cmts.edit', compact('cmts'));
    }

    public function update(Request $request, $id)
    {
        $cmts = Cmts::findOrFail($id);
        $validated = $request->validate([
            'cmtsipaddress' => 'nullable|string|max:45',
            'snmp_community' => 'nullable|string|max:64',
            'description' => 'nullable|string|max:255',
        ]);

        $cmts->update($validated);
        return redirect()->route('admin.cmts.index')->with('success', "CMTS {$cmts->cmtsname} updated.");
    }

    public function destroy($id)
    {
        $cmts = Cmts::findOrFail($id);
        $cmts->delete();
        return redirect()->route('admin.cmts.index')->with('success', "CMTS {$cmts->cmtsname} deleted.");
    }
}
