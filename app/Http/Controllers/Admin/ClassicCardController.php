<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\ClassicCard;
use App\Models\Service;
use Illuminate\Http\Request;

class ClassicCardController extends Controller
{
    public function index(Request $request)
    {
        $query = ClassicCard::query();

        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('pin', 'like', "%{$request->search}%")
                  ->orWhere('servicename', 'like', "%{$request->search}%");
            });
        }

        $cards = $query->orderBy('created_at', 'desc')->paginate(20)->withQueryString();
        return view('admin.classic-cards.index', compact('cards'));
    }

    public function create()
    {
        $services = Service::pluck('srvname', 'srvname');
        return view('admin.classic-cards.create', compact('services'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'pin' => 'required|string|max:64|unique:rm_classic_cards,pin',
            'password' => 'required|string|max:64',
            'status' => 'nullable|string|max:16',
            'gross_value' => 'nullable|numeric|min:0',
            'generated_on' => 'nullable|date',
            'activated_by' => 'nullable|string|max:32',
            'activated_on' => 'nullable|date',
            'valid_till' => 'nullable|date',
            'servicename' => 'nullable|string|max:32',
            'dl_limit' => 'nullable|integer',
            'ul_limit' => 'nullable|integer',
            'total_limit' => 'nullable|integer',
            'online_time_limit' => 'nullable|integer',
            'expiration' => 'nullable|date',
            'available_time' => 'nullable|integer',
        ]);

        $validated['status'] = $validated['status'] ?? 'active';

        ClassicCard::create($validated);

        return redirect()->route('admin.classic-cards.index')->with('success', "Classic card {$validated['pin']} created.");
    }

    public function show($pin)
    {
        $card = ClassicCard::findOrFail($pin);
        return view('admin.classic-cards.show', compact('card'));
    }

    public function edit($pin)
    {
        $card = ClassicCard::findOrFail($pin);
        $services = Service::pluck('srvname', 'srvname');
        return view('admin.classic-cards.edit', compact('card', 'services'));
    }

    public function update(Request $request, $pin)
    {
        $card = ClassicCard::findOrFail($pin);

        $validated = $request->validate([
            'password' => 'nullable|string|max:64',
            'status' => 'nullable|string|max:16',
            'gross_value' => 'nullable|numeric|min:0',
            'generated_on' => 'nullable|date',
            'activated_by' => 'nullable|string|max:32',
            'activated_on' => 'nullable|date',
            'valid_till' => 'nullable|date',
            'servicename' => 'nullable|string|max:32',
            'dl_limit' => 'nullable|integer',
            'ul_limit' => 'nullable|integer',
            'total_limit' => 'nullable|integer',
            'online_time_limit' => 'nullable|integer',
            'expiration' => 'nullable|date',
            'available_time' => 'nullable|integer',
        ]);

        $card->update($validated);

        return redirect()->route('admin.classic-cards.index')->with('success', "Classic card {$card->pin} updated.");
    }

    public function destroy($pin)
    {
        $card = ClassicCard::findOrFail($pin);
        $card->delete();
        return redirect()->route('admin.classic-cards.index')->with('success', "Classic card {$card->pin} deleted.");
    }
}
