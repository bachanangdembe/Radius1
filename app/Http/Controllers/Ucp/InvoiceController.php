<?php
namespace App\Http\Controllers\Ucp;
use App\Http\Controllers\Controller;
use App\Models\Invoice;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class InvoiceController extends Controller
{
    public function index()
    {
        $user = Auth::guard('radius-user')->user();
        $invoices = Invoice::where('username', $user->username)
            ->orderBy('created_at', 'desc')->paginate(20);
        return view('ucp.invoices', compact('invoices'));
    }

    public function show($id)
    {
        $invoice = Invoice::where('username', Auth::guard('radius-user')->user()->username)
            ->findOrFail($id);
        return view('ucp.invoice-show', compact('invoice'));
    }
}
