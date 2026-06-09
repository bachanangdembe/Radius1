<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\ScheduledService;
use App\Models\Service;
use Illuminate\Http\Request;

class ScheduledServiceController extends Controller
{
    public function index(Request $request)
    {
        $query = ScheduledService::query();

        if ($request->search) {
            $query->where('username', 'like', "%{$request->search}%");
        }

        if ($request->status) {
            $query->where('status', $request->status);
        }

        $scheduledServices = $query->orderBy('created_at', 'desc')->paginate(20)->withQueryString();

        return view('admin.scheduled-services.index', compact('scheduledServices'));
    }

    public function create()
    {
        $services = Service::where('enable', 1)->orderBy('srvname')->get();
        return view('admin.scheduled-services.create', compact('services'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'username'     => 'required|string|max:32',
            'old_service'  => 'required|string|max:32',
            'new_service'  => 'required|string|max:32',
            'requested_on' => 'required|date',
            'requested_by' => 'required|string|max:32',
            'scheduled_to' => 'required|date',
            'status'       => 'nullable|string|max:16',
        ]);

        $scheduledService = ScheduledService::create($validated);

        return redirect()->route('admin.scheduled-services.index')
            ->with('success', "Scheduled service #{$scheduledService->id} created.");
    }

    public function show($id)
    {
        $scheduledService = ScheduledService::findOrFail($id);
        return view('admin.scheduled-services.show', compact('scheduledService'));
    }

    public function edit($id)
    {
        $scheduledService = ScheduledService::findOrFail($id);
        $services = Service::where('enable', 1)->orderBy('srvname')->get();
        return view('admin.scheduled-services.edit', compact('scheduledService', 'services'));
    }

    public function update(Request $request, $id)
    {
        $scheduledService = ScheduledService::findOrFail($id);

        $validated = $request->validate([
            'username'     => 'required|string|max:32',
            'old_service'  => 'required|string|max:32',
            'new_service'  => 'required|string|max:32',
            'requested_on' => 'required|date',
            'requested_by' => 'required|string|max:32',
            'scheduled_to' => 'required|date',
            'status'       => 'nullable|string|max:16',
        ]);

        $scheduledService->update($validated);

        return redirect()->route('admin.scheduled-services.index')
            ->with('success', "Scheduled service #{$scheduledService->id} updated.");
    }

    public function destroy($id)
    {
        $scheduledService = ScheduledService::findOrFail($id);
        $scheduledService->delete();

        return redirect()->route('admin.scheduled-services.index')
            ->with('success', "Scheduled service #{$id} deleted.");
    }

    public function approve($id)
    {
        $scheduledService = ScheduledService::findOrFail($id);
        $scheduledService->status = 'approved';
        $scheduledService->save();

        return redirect()->route('admin.scheduled-services.index')
            ->with('success', "Scheduled service #{$id} approved.");
    }

    public function execute($id)
    {
        $scheduledService = ScheduledService::findOrFail($id);
        $scheduledService->status = 'executed';
        $scheduledService->save();

        return redirect()->route('admin.scheduled-services.index')
            ->with('success', "Scheduled service #{$id} marked as executed.");
    }

    public function cancel($id)
    {
        $scheduledService = ScheduledService::findOrFail($id);
        $scheduledService->status = 'cancelled';
        $scheduledService->save();

        return redirect()->route('admin.scheduled-services.index')
            ->with('success', "Scheduled service #{$id} cancelled.");
    }
}
