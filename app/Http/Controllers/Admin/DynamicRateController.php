<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\DynamicRate;
use Illuminate\Http\Request;

class DynamicRateController extends Controller
{
    public function index(Request $request)
    {
        $query = DynamicRate::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('dl_rate', 'like', "%{$request->search}%")
                  ->orWhere('ul_rate', 'like', "%{$request->search}%");
            });
        }
        $dynamicRates = $query->orderBy('day_of_week')->orderBy('start_time')->paginate(20)->withQueryString();
        return view('admin.dynamic-rates.index', compact('dynamicRates'));
    }

    public function create()
    {
        return view('admin.dynamic-rates.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'day_of_week'        => 'required|integer|between:0,6',
            'start_time'         => 'required|date_format:H:i',
            'end_time'           => 'required|date_format:H:i|after:start_time',
            'dl_rate'            => 'required|integer|min:0',
            'ul_rate'            => 'required|integer|min:0',
            'burst_dl'           => 'nullable|integer|min:0',
            'burst_ul'           => 'nullable|integer|min:0',
            'burst_threshold_dl' => 'nullable|integer|min:0',
            'burst_threshold_ul' => 'nullable|integer|min:0',
            'burst_time_dl'      => 'nullable|integer|min:0',
            'burst_time_ul'      => 'nullable|integer|min:0',
            'priority'           => 'nullable|integer|min:0',
        ]);

        $dynamicRate = DynamicRate::create($validated);
        return redirect()->route('admin.dynamic-rates.index')->with('success', "Dynamic Rate #{$dynamicRate->id} created.");
    }

    public function edit($id)
    {
        $dynamicRate = DynamicRate::findOrFail($id);
        return view('admin.dynamic-rates.edit', compact('dynamicRate'));
    }

    public function update(Request $request, $id)
    {
        $dynamicRate = DynamicRate::findOrFail($id);
        $validated = $request->validate([
            'day_of_week'        => 'required|integer|between:0,6',
            'start_time'         => 'required|date_format:H:i',
            'end_time'           => 'required|date_format:H:i|after:start_time',
            'dl_rate'            => 'required|integer|min:0',
            'ul_rate'            => 'required|integer|min:0',
            'burst_dl'           => 'nullable|integer|min:0',
            'burst_ul'           => 'nullable|integer|min:0',
            'burst_threshold_dl' => 'nullable|integer|min:0',
            'burst_threshold_ul' => 'nullable|integer|min:0',
            'burst_time_dl'      => 'nullable|integer|min:0',
            'burst_time_ul'      => 'nullable|integer|min:0',
            'priority'           => 'nullable|integer|min:0',
        ]);

        $dynamicRate->update($validated);
        return redirect()->route('admin.dynamic-rates.index')->with('success', "Dynamic Rate #{$dynamicRate->id} updated.");
    }

    public function destroy($id)
    {
        $dynamicRate = DynamicRate::findOrFail($id);
        $dynamicRate->delete();
        return redirect()->route('admin.dynamic-rates.index')->with('success', "Dynamic Rate #{$dynamicRate->id} deleted.");
    }
}
