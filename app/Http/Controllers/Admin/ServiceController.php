<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Service;
use App\Models\IpPool;
use App\Models\Manager;
use App\Models\Nas;
use Illuminate\Http\Request;

class ServiceController extends Controller
{
    public function index(Request $request)
    {
        $query = Service::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('srvname', 'like', "%{$request->search}%")
                  ->orWhere('description', 'like', "%{$request->search}%");
            });
        }
        if ($request->enable !== null && $request->enable !== '') {
            $query->where('enable', $request->enable);
        }
        $services = $query->orderBy('srvname')->paginate(20)->withQueryString();
        return view('admin.services.index', compact('services'));
    }

    public function create()
    {
        $ippools = IpPool::orderBy('poolname')->get();
        $managers = Manager::orderBy('managername')->get();
        $nases = Nas::orderBy('nasname')->get();
        return view('admin.services.create', compact('ippools', 'managers', 'nases'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'srvname' => 'required|string|max:32|unique:rm_services,srvname',
            'enable' => 'boolean',
            'srctype' => 'nullable|integer',
            'price_net' => 'nullable|numeric',
            'price_gross' => 'nullable|numeric',
            'vat' => 'nullable|numeric',
            'description' => 'nullable|string',
            'dl_limit' => 'nullable|integer',
            'ul_limit' => 'nullable|integer',
            'total_limit' => 'nullable|integer',
            'expiration_limit' => 'nullable|integer',
            'expiration_unit' => 'nullable|string|in:days,months',
            'online_time_limit' => 'nullable|integer',
            'dl_rate' => 'nullable|integer',
            'ul_rate' => 'nullable|integer',
            'priority' => 'nullable|integer',
            'ippool' => 'nullable|string|max:32',
            'available_ucp' => 'boolean',
            'auto_renew' => 'boolean',
            'add_mode_date' => 'boolean',
            'add_mode_traffic' => 'boolean',
            'add_mode_time' => 'boolean',
            'date_unit' => 'nullable|string|max:32',
            'reset_ctr' => 'boolean',
            'ignore_static_ip' => 'boolean',
            'generate_tftp_boot' => 'boolean',
            'advanced_cm_config' => 'boolean',
            'available_for_managers' => 'nullable|array',
            'available_for_managers.*' => 'string|max:64',
            'allowed_nasses' => 'nullable|array',
            'allowed_nasses.*' => 'string|max:64',
        ]);

        $validated['available_for_managers'] = $request->has('available_for_managers') ? implode(',', $request->available_for_managers) : null;
        $validated['allowed_nasses'] = $request->has('allowed_nasses') ? implode(',', $request->allowed_nasses) : null;

        unset($validated['expiration_unit']);

        $service = Service::create($validated);
        return redirect()->route('admin.services.index')->with('success', "Service {$service->srvname} created.");
    }

    public function show($id)
    {
        $service = Service::findOrFail($id);
        return view('admin.services.show', compact('service'));
    }

    public function edit($id)
    {
        $service = Service::findOrFail($id);
        $ippools = IpPool::orderBy('poolname')->get();
        $managers = Manager::orderBy('managername')->get();
        $nases = Nas::orderBy('nasname')->get();
        return view('admin.services.edit', compact('service', 'ippools', 'managers', 'nases'));
    }

    public function update(Request $request, $id)
    {
        $service = Service::findOrFail($id);
        $validated = $request->validate([
            'enable' => 'boolean',
            'srctype' => 'nullable|integer',
            'price_net' => 'nullable|numeric',
            'price_gross' => 'nullable|numeric',
            'vat' => 'nullable|numeric',
            'description' => 'nullable|string',
            'dl_limit' => 'nullable|integer',
            'ul_limit' => 'nullable|integer',
            'total_limit' => 'nullable|integer',
            'expiration_limit' => 'nullable|integer',
            'expiration_unit' => 'nullable|string|in:days,months',
            'online_time_limit' => 'nullable|integer',
            'dl_rate' => 'nullable|integer',
            'ul_rate' => 'nullable|integer',
            'priority' => 'nullable|integer',
            'ippool' => 'nullable|string|max:32',
            'available_ucp' => 'boolean',
            'auto_renew' => 'boolean',
            'add_mode_date' => 'boolean',
            'add_mode_traffic' => 'boolean',
            'add_mode_time' => 'boolean',
            'date_unit' => 'nullable|string|max:32',
            'reset_ctr' => 'boolean',
            'ignore_static_ip' => 'boolean',
            'generate_tftp_boot' => 'boolean',
            'advanced_cm_config' => 'boolean',
            'available_for_managers' => 'nullable|array',
            'available_for_managers.*' => 'string|max:64',
            'allowed_nasses' => 'nullable|array',
            'allowed_nasses.*' => 'string|max:64',
        ]);

        $validated['available_for_managers'] = $request->has('available_for_managers') ? implode(',', $request->available_for_managers) : null;
        $validated['allowed_nasses'] = $request->has('allowed_nasses') ? implode(',', $request->allowed_nasses) : null;

        unset($validated['expiration_unit']);

        $service->update($validated);
        return redirect()->route('admin.services.index')->with('success', "Service {$service->srvname} updated.");
    }

    public function destroy($id)
    {
        $service = Service::findOrFail($id);
        $service->delete();
        return redirect()->route('admin.services.index')->with('success', "Service {$service->srvname} deleted.");
    }
}
