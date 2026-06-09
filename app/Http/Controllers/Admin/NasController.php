<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Nas;
use Illuminate\Http\Request;

class NasController extends Controller
{
    public function index(Request $request)
    {
        $query = Nas::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('nasname', 'like', "%{$request->search}%")
                  ->orWhere('nasipaddress', 'like', "%{$request->search}%")
                  ->orWhere('description', 'like', "%{$request->search}%");
            });
        }
        if ($request->type) {
            $query->where('type', $request->type);
        }
        $nas_devices = $query->orderBy('nasname')->paginate(20)->withQueryString();
        return view('admin.nas.index', compact('nas_devices'));
    }

    public function create()
    {
        return view('admin.nas.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'nasname' => 'required|string|max:128|unique:rm_nas,nasname',
            'nasipaddress' => 'nullable|string|max:45',
            'type' => 'nullable|string|max:32',
            'secret' => 'nullable|string|max:64',
            'password' => 'nullable|string|max:64',
            'description' => 'nullable|string|max:255',
            'community' => 'nullable|string|max:64',
            'apiusername' => 'nullable|string|max:64',
            'apipassword' => 'nullable|string|max:64',
            'enable_mtik_api' => 'boolean',
            'cisco_bandwidth' => 'nullable|string|max:32',
        ]);

        $nas = Nas::create($validated);
        return redirect()->route('admin.nas.index')->with('success', "NAS {$nas->nasname} created.");
    }

    public function show($id)
    {
        $nas = Nas::findOrFail($id);
        return view('admin.nas.show', compact('nas'));
    }

    public function edit($id)
    {
        $nas = Nas::findOrFail($id);
        return view('admin.nas.edit', compact('nas'));
    }

    public function update(Request $request, $id)
    {
        $nas = Nas::findOrFail($id);
        $validated = $request->validate([
            'nasipaddress' => 'nullable|string|max:45',
            'type' => 'nullable|string|max:32',
            'secret' => 'nullable|string|max:64',
            'password' => 'nullable|string|max:64',
            'description' => 'nullable|string|max:255',
            'community' => 'nullable|string|max:64',
            'apiusername' => 'nullable|string|max:64',
            'apipassword' => 'nullable|string|max:64',
            'enable_mtik_api' => 'boolean',
            'cisco_bandwidth' => 'nullable|string|max:32',
        ]);

        $nas->update($validated);
        return redirect()->route('admin.nas.index')->with('success', "NAS {$nas->nasname} updated.");
    }

    public function destroy($id)
    {
        $nas = Nas::findOrFail($id);
        $nas->delete();
        return redirect()->route('admin.nas.index')->with('success', "NAS {$nas->nasname} deleted.");
    }
}
