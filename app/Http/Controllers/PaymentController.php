<?php

namespace App\Http\Controllers;

use App\Models\Invoice;
use App\Models\Setting;
use App\Services\PaymentService;
use Illuminate\Http\Request;

class PaymentController extends Controller
{
    protected $paymentService;

    public function __construct()
    {
        $this->paymentService = new PaymentService();
    }

    public function verifyKhalti(Request $request)
    {
        $request->validate([
            'token' => 'required|string',
            'amount' => 'required|numeric',
            'invoice_id' => 'required|integer',
        ]);

        $invoice = Invoice::findOrFail($request->invoice_id);
        $amountPaisa = $request->amount; // Khalti sends in paisa

        $result = $this->paymentService->verifyKhalti($request->token, $amountPaisa);

        if ($result['success']) {
            $invoice->update([
                'paid' => 1,
                'paymode' => 'Khalti',
                'payment_completed_on' => now(),
                'gw_transaction_id' => $result['transaction_id'],
            ]);
            return response()->json(['success' => true, 'message' => __('messages.operation_successful')]);
        }

        return response()->json(['success' => false, 'message' => $result['message'] ?? __('messages.operation_failed')], 422);
    }

    public function verifyESewa(Request $request)
    {
        $request->validate([
            'refId' => 'required|string',
            'oid' => 'required|string',
            'amt' => 'required|numeric',
        ]);

        $invoice = Invoice::findOrFail($request->oid);

        $result = $this->paymentService->verifyESewa($request->refId, $request->amt);

        if ($result['success']) {
            $invoice->update([
                'paid' => 1,
                'paymode' => 'eSewa',
                'payment_completed_on' => now(),
                'gw_transaction_id' => $result['transaction_id'],
            ]);
            return redirect()->route('ucp.invoices')->with('success', __('messages.operation_successful'));
        }

        return redirect()->route('ucp.invoices')->with('error', __('messages.operation_failed'));
    }

    public function eSewaSuccess(Request $request)
    {
        return $this->verifyESewa($request);
    }

    public function khaltiInitiate(Request $request)
    {
        $request->validate([
            'invoice_id' => 'required|integer',
        ]);

        $invoice = Invoice::findOrFail($request->invoice_id);
        $amountPaisa = $invoice->total * 100;

        return response()->json([
            'amount' => $amountPaisa,
            'invoice_id' => $invoice->id,
            'product_name' => $invoice->description ?? "Invoice #{$invoice->id}",
        ]);
    }

    public function gatewayReturn(Request $request, $gateway)
    {
        $gateways = ['khalti', 'esewa', 'paypal', 'stripe'];
        if (!in_array($gateway, $gateways)) {
            abort(404);
        }

        $invoiceId = $request->invoice_id;
        $invoice = $invoiceId ? Invoice::find($invoiceId) : null;

        return redirect()->route('ucp.invoices')->with(
            $invoice && $invoice->paid ? 'success' : 'error',
            $invoice && $invoice->paid ? __('messages.operation_successful') : __('messages.operation_failed')
        );
    }

    public function stripeSuccess(Request $request)
    {
        $request->validate(['session_id' => 'required|string', 'invoice_id' => 'required|integer']);

        $invoice = Invoice::findOrFail($request->invoice_id);

        $result = $this->paymentService->verifyStripe($request->session_id);

        if ($result['success']) {
            $invoice->update([
                'paid' => 1,
                'paymode' => 'Stripe',
                'payment_completed_on' => now(),
                'gw_transaction_id' => $result['transaction_id'],
            ]);
            return redirect()->route('ucp.invoices')->with('success', __('messages.operation_successful'));
        }

        return redirect()->route('ucp.invoices')->with('error', __('messages.operation_failed'));
    }

    public function paypalSuccess(Request $request)
    {
        $request->validate(['order_id' => 'required|string', 'invoice_id' => 'required|integer']);

        $invoice = Invoice::findOrFail($request->invoice_id);

        $result = $this->paymentService->verifyPayPal($request->order_id);

        if ($result['success']) {
            $invoice->update([
                'paid' => 1,
                'paymode' => 'PayPal',
                'payment_completed_on' => now(),
                'gw_transaction_id' => $result['transaction_id'],
            ]);
            return redirect()->route('ucp.invoices')->with('success', __('messages.operation_successful'));
        }

        return redirect()->route('ucp.invoices')->with('error', __('messages.operation_failed'));
    }

    public function webhook(Request $request, $gateway)
    {
        $gateways = ['khalti', 'esewa', 'paypal', 'stripe'];
        if (!in_array($gateway, $gateways)) {
            return response()->json(['error' => 'Invalid gateway'], 400);
        }

        \Log::info("Payment webhook received [$gateway]", $request->all());

        return response()->json(['success' => true]);
    }
}
