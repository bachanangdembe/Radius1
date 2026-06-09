<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Olt;
use App\Services\OltService;
use Illuminate\Http\Request;

class OltController extends Controller
{
    protected $oltService;

    public function __construct(OltService $oltService)
    {
        $this->oltService = $oltService;
    }

    public function index(Request $request)
    {
        $query = Olt::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('name', 'like', "%{$request->search}%")
                  ->orWhere('ip', 'like', "%{$request->search}%")
                  ->orWhere('vendor', 'like', "%{$request->search}%");
            });
        }
        $olts = $query->orderBy('name')->paginate(20)->withQueryString();
        return view('admin.olts.index', compact('olts'));
    }

    public function create()
    {
        return view('admin.olts.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:64|unique:rm_olts,name',
            'ip' => 'required|string|max:45',
            'port' => 'nullable|integer|min:1|max:65535',
            'vendor' => 'required|in:vsol,bdcom,hsgq,huawei',
            'model' => 'nullable|string|max:64',
            'snmp_community' => 'nullable|string|max:64',
            'snmp_version' => 'nullable|in:v1,v2c,v3',
            'username' => 'nullable|string|max:64',
            'password' => 'nullable|string|max:255',
            'ssh_port' => 'nullable|integer|min:1|max:65535',
            'location' => 'nullable|string|max:128',
            'description' => 'nullable|string',
            'enable' => 'boolean',
        ]);

        Olt::create($validated);

        return redirect()->route('admin.olts.index')
            ->with('success', 'OLT created successfully.');
    }

    public function show(Olt $olt)
    {
        $onts = [];
        try {
            $onts = $this->oltService->getOntList($olt);
        } catch (\Exception $e) {
            return back()->withErrors(['connect' => 'Failed to connect: ' . $e->getMessage()]);
        }
        return view('admin.olts.show', compact('olt', 'onts'));
    }

    public function edit(Olt $olt)
    {
        return view('admin.olts.edit', compact('olt'));
    }

    public function update(Request $request, Olt $olt)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:64|unique:rm_olts,name,' . $olt->id,
            'ip' => 'required|string|max:45',
            'port' => 'nullable|integer|min:1|max:65535',
            'vendor' => 'required|in:vsol,bdcom,hsgq,huawei',
            'model' => 'nullable|string|max:64',
            'snmp_community' => 'nullable|string|max:64',
            'snmp_version' => 'nullable|in:v1,v2c,v3',
            'username' => 'nullable|string|max:64',
            'password' => 'nullable|string|max:255',
            'ssh_port' => 'nullable|integer|min:1|max:65535',
            'location' => 'nullable|string|max:128',
            'description' => 'nullable|string',
            'enable' => 'boolean',
        ]);

        if (empty($validated['password'])) {
            unset($validated['password']);
        }

        $olt->update($validated);

        return redirect()->route('admin.olts.index')
            ->with('success', 'OLT updated successfully.');
    }

    public function destroy(Olt $olt)
    {
        $olt->delete();
        return redirect()->route('admin.olts.index')
            ->with('success', 'OLT deleted successfully.');
    }

    public function ontList(Olt $olt)
    {
        try {
            $onts = $this->oltService->getOntList($olt);
            return response()->json(['success' => true, 'data' => $onts]);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 500);
        }
    }

    public function ontStatus(Olt $olt, string $interface)
    {
        try {
            $status = $this->oltService->getOntStatus($olt, $interface);
            return response()->json(['success' => true, 'data' => $status]);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 500);
        }
    }

    public function rebootOnt(Request $request, Olt $olt)
    {
        $request->validate(['interface' => 'required|string']);

        try {
            $result = $this->oltService->rebootOnt($olt, $request->interface);
            if ($result) {
                return back()->with('success', "ONT {$request->interface} reboot command sent.");
            }
            return back()->withErrors(['reboot' => "Failed to reboot ONT {$request->interface}."]);
        } catch (\Exception $e) {
            return back()->withErrors(['reboot' => $e->getMessage()]);
        }
    }

    public function signals(Olt $olt)
    {
        try {
            $signals = $this->oltService->getSignalLevels($olt);
            return response()->json(['success' => true, 'data' => $signals]);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 500);
        }
    }
}
