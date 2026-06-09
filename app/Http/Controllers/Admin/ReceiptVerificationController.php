<?php
namespace App\Http\Controllers\Admin;
use App\Http\Controllers\Controller;
use App\Models\ManagerTransaction;
use App\Models\Invoice;
use App\Models\Manager;
use Illuminate\Http\Request;

class ReceiptVerificationController extends Controller
{
    public function index(Request $request)
    {
        $query = ManagerTransaction::with('manager')->where('amount', '>', 0);
        if ($request->status) {
            $query->where('status', $request->status);
        }
        $transactions = $query->orderBy('created_at', 'desc')->paginate(20);

        $invoiceMap = Invoice::whereIn('gw_transaction_id', $transactions->pluck('id'))
            ->where('paymode', 'deposit')
            ->get()->keyBy('gw_transaction_id');

        return view('admin.receipts.index', compact('transactions', 'invoiceMap'));
    }

    public function approve($id)
    {
        $transaction = ManagerTransaction::findOrFail($id);
        $transaction->status = 'completed';
        $transaction->processed_date = now();
        $transaction->save();

        $manager = Manager::find($transaction->managername);
        if ($manager) {
            $manager->increment('balance', $transaction->amount * 2);
        }

        Invoice::where('gw_transaction_id', $id)->where('paymode', 'deposit')->update([
            'paid' => true,
            'payment_completed_on' => now(),
        ]);

        return redirect()->route('admin.receipts.index')
            ->with('success', "Transaction {$id} approved. Balance credited.");
    }

    public function reject($id)
    {
        $transaction = ManagerTransaction::findOrFail($id);
        $transaction->status = 'rejected';
        $transaction->processed_date = now();
        $transaction->save();

        Invoice::where('gw_transaction_id', $id)->where('paymode', 'deposit')->update([
            'paid' => false,
        ]);

        return redirect()->route('admin.receipts.index')
            ->with('success', "Transaction {$id} rejected.");
    }
}
