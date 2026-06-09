<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\CardSeries;
use App\Models\RefillCard;
use App\Models\UserGroup;
use App\Models\Service;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class CardSeriesController extends Controller
{
    public function index(Request $request)
    {
        $query = CardSeries::query();
        if ($request->search) {
            $query->where('series', 'like', "%{$request->search}%")
                  ->orWhere('servicename', 'like', "%{$request->search}%");
        }
        $series = $query->orderBy('created_at', 'desc')->paginate(20)->withQueryString();
        return view('admin.card-series.index', compact('series'));
    }

    public function create()
    {
        $services = Service::pluck('srvname', 'srvname');
        $servicePrices = Service::pluck('price_gross', 'srvname');
        $groups = UserGroup::pluck('groupname', 'groupname');
        return view('admin.card-series.create', compact('services', 'servicePrices', 'groups'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'series' => 'required|string|max:64|unique:rm_card_series,series',
            'cardtype' => 'nullable|string|max:16',
            'quantity' => 'required|integer|min:1|max:10000',
            'gross_value' => 'required|numeric|min:0',
            'valid_till' => 'nullable|date',
            'servicename' => 'nullable|string|max:32',
            'dl_limit' => 'nullable|integer',
            'ul_limit' => 'nullable|integer',
            'total_limit' => 'nullable|integer',
            'online_time_limit' => 'nullable|integer',
            'expiration_type' => 'nullable|string|max:32',
            'available_time' => 'nullable|integer',
            'pin_length' => 'nullable|integer|min:4|max:16',
            'password_length' => 'nullable|integer|min:4|max:16',
            'simuse' => 'integer|min:1',
            'prefix' => 'nullable|string|max:8',
            'groupname' => 'nullable|string|max:32',
            'sms_verify' => 'boolean',
            'generated_on' => 'nullable|date',
        ]);

        $series = CardSeries::create($validated);

        $pinLength = $validated['pin_length'] ?? 6;
        $passwordLength = $validated['password_length'] ?? 6;
        $prefix = $validated['prefix'] ?? '';
        $quantity = $validated['quantity'];

        for ($i = 0; $i < $quantity; $i++) {
            $pin = $prefix . Str::upper(Str::random($pinLength));
            RefillCard::create([
                'pin' => $pin,
                'series' => $series->series,
                'password' => Str::upper(Str::random($passwordLength)),
                'status' => 'active',
                'gross_value' => $series->gross_value,
                'generated_on' => now(),
                'valid_till' => $series->valid_till,
                'servicename' => $series->servicename,
                'dl_limit' => $series->dl_limit,
                'ul_limit' => $series->ul_limit,
                'total_limit' => $series->total_limit,
                'online_time_limit' => $series->online_time_limit,
                'available_time' => $series->available_time,
            ]);
        }

        return redirect()->route('admin.card-series.index')->with('success', "Series {$series->series} created with {$quantity} cards.");
    }

    public function show($id)
    {
        $series = CardSeries::with('refillCards')->findOrFail($id);
        return view('admin.card-series.show', compact('series'));
    }

    public function edit($id)
    {
        $series = CardSeries::findOrFail($id);
        $services = Service::pluck('srvname', 'srvname');
        $servicePrices = Service::pluck('price_gross', 'srvname');
        $groups = UserGroup::pluck('groupname', 'groupname');
        return view('admin.card-series.edit', compact('series', 'services', 'servicePrices', 'groups'));
    }

    public function update(Request $request, $id)
    {
        $series = CardSeries::findOrFail($id);
        $validated = $request->validate([
            'cardtype' => 'nullable|string|max:16',
            'gross_value' => 'required|numeric|min:0',
            'valid_till' => 'nullable|date',
            'servicename' => 'nullable|string|max:32',
            'dl_limit' => 'nullable|integer',
            'ul_limit' => 'nullable|integer',
            'total_limit' => 'nullable|integer',
            'online_time_limit' => 'nullable|integer',
            'expiration_type' => 'nullable|string|max:32',
            'available_time' => 'nullable|integer',
            'simuse' => 'integer|min:1',
            'groupname' => 'nullable|string|max:32',
            'sms_verify' => 'boolean',
        ]);

        $series->update($validated);
        return redirect()->route('admin.card-series.index')->with('success', "Series {$series->series} updated.");
    }

    public function destroy($id)
    {
        $series = CardSeries::findOrFail($id);
        $series->refillCards()->delete();
        $series->delete();
        return redirect()->route('admin.card-series.index')->with('success', "Series {$series->series} deleted.");
    }

    public function printCards($id)
    {
        $series = CardSeries::with('refillCards')->findOrFail($id);
        $companyName = \App\Models\Setting::where('setting', 'company_name')->value('value') ?? config('app.name');
        return view('admin.card-series.print-cards', compact('series', 'companyName'));
    }
}
