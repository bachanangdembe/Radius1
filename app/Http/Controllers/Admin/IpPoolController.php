<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\IpPool;
use Illuminate\Http\Request;

class IpPoolController extends Controller
{
    public function index(Request $request)
    {
        $query = IpPool::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('poolname', 'like', "%{$request->search}%")
                  ->orWhere('description', 'like', "%{$request->search}%");
            });
        }
        $ipPools = $query->orderBy('poolname')->paginate(20)->withQueryString();
        return view('admin.ip-pools.index', compact('ipPools'));
    }

    public function create()
    {
        return view('admin.ip-pools.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'poolname' => 'required|string|max:64|unique:rm_ippools,poolname',
            'first_ip' => 'nullable|string|max:45',
            'last_ip' => 'nullable|string|max:45',
            'next_pool' => 'nullable|string|max:64',
            'description' => 'nullable|string|max:255',
            'type' => 'nullable|string|max:16',
        ]);

        $ipPool = IpPool::create($validated);
        return redirect()->route('admin.ip-pools.index')->with('success', "IP Pool {$ipPool->poolname} created.");
    }

    public function show($id)
    {
        $ipPool = IpPool::findOrFail($id);
        return view('admin.ip-pools.show', compact('ipPool'));
    }

    public function edit($id)
    {
        $ipPool = IpPool::findOrFail($id);
        return view('admin.ip-pools.edit', compact('ipPool'));
    }

    public function update(Request $request, $id)
    {
        $ipPool = IpPool::findOrFail($id);
        $validated = $request->validate([
            'first_ip' => 'nullable|string|max:45',
            'last_ip' => 'nullable|string|max:45',
            'next_pool' => 'nullable|string|max:64',
            'description' => 'nullable|string|max:255',
            'type' => 'nullable|string|max:16',
        ]);

        $ipPool->update($validated);
        return redirect()->route('admin.ip-pools.index')->with('success', "IP Pool {$ipPool->poolname} updated.");
    }

    public function destroy($id)
    {
        $ipPool = IpPool::findOrFail($id);
        $ipPool->delete();
        return redirect()->route('admin.ip-pools.index')->with('success', "IP Pool {$ipPool->poolname} deleted.");
    }
}
