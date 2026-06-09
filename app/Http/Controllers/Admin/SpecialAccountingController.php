<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\SpecialAccounting;
use Illuminate\Http\Request;

class SpecialAccountingController extends Controller
{
    public function index()
    {
        $records = SpecialAccounting::orderBy('day_of_week')->orderBy('start_time')->paginate(20);
        return view('admin.special-accounting.index', compact('records'));
    }

    public function create()
    {
        return view('admin.special-accounting.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'day_of_week' => 'required|integer|between:0,6',
            'start_time' => 'required|date_format:H:i',
            'end_time' => 'required|date_format:H:i|after:start_time',
            'time_ratio' => 'required|numeric|min:0|max:999.99',
            'dl_ratio' => 'required|numeric|min:0|max:999.99',
            'ul_ratio' => 'required|numeric|min:0|max:999.99',
            'connection_allowed' => 'required|in:yes,no',
        ]);

        $record = SpecialAccounting::create($validated);
        return redirect()->route('admin.special-accounting.index')->with('success', 'Special accounting rule created.');
    }

    public function edit($id)
    {
        $record = SpecialAccounting::findOrFail($id);
        return view('admin.special-accounting.edit', compact('record'));
    }

    public function update(Request $request, $id)
    {
        $record = SpecialAccounting::findOrFail($id);
        $validated = $request->validate([
            'day_of_week' => 'required|integer|between:0,6',
            'start_time' => 'required|date_format:H:i',
            'end_time' => 'required|date_format:H:i|after:start_time',
            'time_ratio' => 'required|numeric|min:0|max:999.99',
            'dl_ratio' => 'required|numeric|min:0|max:999.99',
            'ul_ratio' => 'required|numeric|min:0|max:999.99',
            'connection_allowed' => 'required|in:yes,no',
        ]);

        $record->update($validated);
        return redirect()->route('admin.special-accounting.index')->with('success', 'Special accounting rule updated.');
    }

    public function destroy($id)
    {
        $record = SpecialAccounting::findOrFail($id);
        $record->delete();
        return redirect()->route('admin.special-accounting.index')->with('success', 'Special accounting rule deleted.');
    }
}
