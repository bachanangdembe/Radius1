<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Invoice;
use App\Models\User;
use Illuminate\Http\Request;

class InvoiceController extends Controller
{
    public function index(Request $request)
    {
        $query = Invoice::query();

        $manager = auth('manager')->user();
        if ($manager && !$manager->list_services) {
            $query->where('managername', $manager->managername);
        }

        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('inv_number', 'like', "%{$request->search}%")
                  ->orWhere('username', 'like', "%{$request->search}%")
                  ->orWhere('fullname', 'like', "%{$request->search}%");
            });
        }

        if ($request->paid !== null && $request->paid !== '') {
            $query->where('paid', $request->paid);
        }

        if ($request->username) {
            $query->where('username', $request->username);
        }

        if ($request->date_from) {
            $query->whereDate('inv_date', '>=', $request->date_from);
        }

        if ($request->date_to) {
            $query->whereDate('inv_date', '<=', $request->date_to);
        }

        $invoices = $query->orderBy('id', 'desc')->paginate(20)->withQueryString();
        return view('admin.invoices.index', compact('invoices'));
    }

    public function show($id)
    {
        $invoice = Invoice::with(['user', 'manager'])->findOrFail($id);
        return view('admin.invoices.show', compact('invoice'));
    }

    public function update(Request $request, $id)
    {
        $invoice = Invoice::findOrFail($id);
        $validated = $request->validate([
            'paid' => 'required|boolean',
            'comment' => 'nullable|string',
        ]);

        if ($validated['paid'] && !$invoice->paid) {
            $validated['payment_completed_on'] = now();
        } elseif (!$validated['paid']) {
            $validated['payment_completed_on'] = null;
        }

        $invoice->update($validated);
        return redirect()->route('admin.invoices.show', $invoice->id)->with('success', 'Invoice updated.');
    }

    public function edit($id)
    {
        $invoice = Invoice::findOrFail($id);
        return view('admin.invoices.edit', compact('invoice'));
    }

    public function download($id)
    {
        $invoice = Invoice::with(['user', 'manager'])->findOrFail($id);
        return view('admin.invoices.pdf', compact('invoice'));
    }

    public function destroy($id)
    {
        if (!auth('manager')->user()->edit_invoices) {
            return back()->with('error', 'You do not have permission to delete invoices.');
        }
        $invoice = Invoice::findOrFail($id);
        $invoice->delete();
        return redirect()->route('admin.invoices.index')->with('success', 'Invoice deleted.');
    }
}
