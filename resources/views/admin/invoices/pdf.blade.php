<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>{{ __('messages.invoice') }} {{ $invoice->inv_number }}</title>
    <style>
        body { font-family: 'Times New Roman', Times, serif; font-size: 14px; color: #333; margin: 40px; }
        .header { width: 100%; margin-bottom: 20px; }
        .header td { vertical-align: middle; }
        .header h1 { margin: 0; font-size: 24px; }
        .header p { margin: 2px 0; color: #666; }
        .details { width: 100%; margin-bottom: 20px; }
        .details td { padding: 4px 8px; }
        table.items { width: 100%; border-collapse: collapse; margin-bottom: 20px; }
        table.items th { background: #f5f5f5; padding: 10px 8px; text-align: left; border-bottom: 2px solid #ddd; }
        table.items td { padding: 8px; border-bottom: 1px solid #eee; }
        .totals { width: 300px; margin-left: auto; }
        .totals td { padding: 4px 8px; }
        .totals .grand { font-weight: bold; font-size: 16px; border-top: 2px solid #333; }
        .footer { text-align: center; margin-top: 40px; color: #999; font-size: 12px; }
        .status-paid { color: #1b8a4a; font-weight: bold; }
        @media print { body { margin: 20px; } }
    </style>
</head>
<body>
@php $companyName = App\Models\Setting::where('setting', 'company_name')->value('value') ?? config('app.name', 'RadiusManager'); @endphp
    <table class="header">
        <tr>
            <td style="width:180px"><img src="{{ asset('images/logo.png') }}" alt="{{ $companyName }}" height="55"></td>
            <td style="text-align:right">
                <h1>{{ strtoupper(__('messages.invoice')) }}</h1>
                <p>{{ __('messages.invoice_no') }}: {{ $invoice->inv_number }}</p>
                <p>{{ __('messages.date') }}: {{ $invoice->inv_date ? $invoice->inv_date->format('Y-m-d') : '-' }}</p>
            </td>
        </tr>
    </table>
    <table class="details">
        <tr><td><strong>{{ __('messages.bill_to') }}:</strong></td><td>{{ $invoice->fullname ?? $invoice->username ?? '-' }}</td></tr>
        @if($invoice->address)<tr><td></td><td>{{ $invoice->address }}</td></tr>@endif
        @if($invoice->city || $invoice->state)<tr><td></td><td>{{ $invoice->city }}, {{ $invoice->state }} {{ $invoice->zip }}</td></tr>@endif
        @if($invoice->user?->email)<tr><td></td><td>{{ $invoice->user->email }}</td></tr>@endif
    </table>
    <table class="items">
        <thead>
            <tr>
                <th>{{ __('messages.description') }}</th>
                <th style="text-align:right">{{ __('messages.amount') }}</th>
            </tr>
        </thead>
        <tbody>
            <tr>
                <td>{{ $invoice->description ?? __('messages.service_payment') }}</td>
                <td style="text-align:right">{{ number_format($invoice->price_gross, 2) }}</td>
            </tr>
        </tbody>
    </table>
    <table class="totals">
        <tr><td>{{ __('messages.net') }}</td><td style="text-align:right">{{ number_format($invoice->price_net, 2) }}</td></tr>
        <tr><td>{{ __('messages.vat') }} ({{ $invoice->vat_percent }}%)</td><td style="text-align:right">{{ number_format($invoice->vat, 2) }}</td></tr>
        <tr class="grand"><td>{{ __('messages.total') }}</td><td style="text-align:right">{{ number_format($invoice->price_gross, 2) }}</td></tr>
        @if($invoice->paid)<tr><td colspan="2" class="status-paid" style="text-align:right;padding-top:10px">&#10003; {{ __('messages.paid') }} {{ $invoice->payment_completed_on ? __('messages.on') . ' ' . $invoice->payment_completed_on->format('Y-m-d') : '' }}</td></tr>@endif
    </table>
    @if($invoice->new_expiration)
    <p style="margin-top:20px"><strong>{{ __('messages.service_valid_until') }}:</strong> {{ $invoice->new_expiration }}</p>
    @endif
    <div class="footer">
        <p>{{ __('messages.thank_you_business') }}</p>
    </div>
    <script>window.print();</script>
</body>
</html>