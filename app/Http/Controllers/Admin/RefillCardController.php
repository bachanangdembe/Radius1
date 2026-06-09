<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\RefillCard;
use App\Models\CardSeries;
use Illuminate\Http\Request;

class RefillCardController extends Controller
{
    public function index(Request $request)
    {
        $query = RefillCard::with('cardSeries');

        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('pin', 'like', "%{$request->search}%")
                  ->orWhere('series', 'like', "%{$request->search}%")
                  ->orWhere('activated_by', 'like', "%{$request->search}%");
            });
        }

        if ($request->status) {
            $query->where('status', $request->status);
        }

        if ($request->series) {
            $query->where('series', $request->series);
        }

        $cards = $query->orderBy('generated_on', 'desc')->paginate(20)->withQueryString();
        $series = CardSeries::pluck('series', 'series');
        return view('admin.refill-cards.index', compact('cards', 'series'));
    }

    public function show($id)
    {
        $card = RefillCard::with('cardSeries')->findOrFail($id);
        return view('admin.refill-cards.show', compact('card'));
    }

    public function update(Request $request, $id)
    {
        $card = RefillCard::findOrFail($id);
        $validated = $request->validate([
            'status' => 'required|string|in:active,revoked,expired',
        ]);

        $card->update($validated);
        return redirect()->route('admin.refill-cards.index')->with('success', "Card {$card->pin} status updated to {$validated['status']}.");
    }

    public function edit($id)
    {
        $card = RefillCard::with('cardSeries')->findOrFail($id);
        return view('admin.refill-cards.edit', compact('card'));
    }

    public function showCard($id)
    {
        $card = RefillCard::with('cardSeries')->findOrFail($id);
        $companyName = \App\Models\Setting::where('setting', 'company_name')->value('value') ?? config('app.name');
        return view('admin.refill-cards.card', compact('card', 'companyName'));
    }
}
