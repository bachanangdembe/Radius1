@extends('admin.layouts.app')
@section('title', __('messages.invoice_details'))
@section('content')
<div class="d-flex justify-content-between align-items-center" style="margin-bottom:4px">
    <h5 class="mb-0">{{ __('messages.invoice') }} #{{ $invoice->inv_number ?? $invoice->id }}</h5>
    <div>
        @if(!$invoice->paid)
            <form method="POST" action="{{ route('admin.invoices.update', $invoice->id) }}" class="d-inline">
                @csrf @method('PUT')
                <input type="hidden" name="paid" value="1">
                <button type="submit" class="btn btn-success btn-sm" onclick="return confirm('{{ __('messages.mark_as_paid_question') }}')"><i class="bi bi-check-lg"></i></button>
            </form>
        @endif
        @if(auth('manager')->user()->edit_invoices)
        <form method="POST" action="{{ route('admin.invoices.destroy', $invoice->id) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_invoice_confirm', ['id' => $invoice->inv_number ?? $invoice->id]) }}')">
            @csrf @method('DELETE')
            <button type="submit" class="btn btn-danger btn-sm"><i class="bi bi-trash"></i></button>
        </form>
        @endif
        <a href="{{ route('admin.invoices.download', $invoice->id) }}" class="btn btn-outline-info btn-sm" target="_blank"><i class="bi bi-download"></i></a>
        <a href="{{ route('admin.invoices.index') }}" class="btn btn-outline-secondary btn-sm"><i class="bi bi-arrow-left"></i></a>
    </div>
</div>
<div class="row g-1">
    <div class="col-md-6">
        <div class="card" style="margin-bottom:4px">
            <div class="card-header" style="padding:4px 8px;font-size:0.8rem">{{ __('messages.invoice_info') }}</div>
            <div class="card-body" style="padding:4px 8px">
                <table class="table table-sm mb-0" style="font-size:0.8rem">
                    <tr><th style="width:150px">{{ __('messages.invoice_no') }}</th><td>{{ $invoice->inv_number ?? $invoice->id }}</td></tr>
                    <tr><th>{{ __('messages.date') }}</th><td>{{ $invoice->inv_date ? $invoice->inv_date->format('Y-m-d H:i') : '-' }}</td></tr>
                    <tr><th>{{ __('messages.username') }}</th><td>{{ $invoice->username ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.manager') }}</th><td>{{ $invoice->managername ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.status') }}</th><td>@if($invoice->paid)<span class="badge badge-success">{{ __('messages.paid') }}</span>@else<span class="badge badge-warning">{{ __('messages.unpaid') }}</span>@endif</td></tr>
                    <tr><th>{{ __('messages.payment_mode') }}</th><td>{{ $invoice->paymode ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.payment_completed') }}</th><td>{{ $invoice->payment_completed_on ? $invoice->payment_completed_on->format('Y-m-d H:i') : '-' }}</td></tr>
                    <tr><th>{{ __('messages.invoice_type') }}</th><td>{{ $invoice->inv_type ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.transaction_id') }}</th><td>{{ $invoice->gw_transaction_id ?? '-' }}</td></tr>
                </table>
            </div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card" style="margin-bottom:4px">
            <div class="card-header" style="padding:4px 8px;font-size:0.8rem">{{ __('messages.pricing') }}</div>
            <div class="card-body" style="padding:4px 8px">
                <table class="table table-sm mb-0" style="font-size:0.8rem">
                    <tr><th style="width:150px">{{ __('messages.price_net') }}</th><td>{{ number_format($invoice->price_net, 2) }}</td></tr>
                    <tr><th>{{ __('messages.vat_percent') }}</th><td>{{ number_format($invoice->vat_percent, 2) }}%</td></tr>
                    <tr><th>{{ __('messages.vat_amount') }}</th><td>{{ number_format($invoice->vat, 2) }}</td></tr>
                    <tr><th>{{ __('messages.price_gross') }}</th><td><strong>{{ number_format($invoice->price_gross, 2) }}</strong></td></tr>
                    <tr><th>{{ __('messages.balance') }}</th><td>{{ $invoice->balance ? number_format($invoice->balance, 2) : '-' }}</td></tr>
                </table>
            </div>
        </div>
        <div class="card" style="margin-bottom:4px">
            <div class="card-header" style="padding:4px 8px;font-size:0.8rem">{{ __('messages.customer_info') }}</div>
            <div class="card-body" style="padding:4px 8px">
                <table class="table table-sm mb-0" style="font-size:0.8rem">
                    <tr><th style="width:150px">{{ __('messages.full_name') }}</th><td>{{ $invoice->fullname ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.address') }}</th><td>{{ $invoice->address ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.city') }}</th><td>{{ $invoice->city ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.state') }}</th><td>{{ $invoice->state ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.zip') }}</th><td>{{ $invoice->zip ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.country') }}</th><td>{{ $invoice->country ?? '-' }}</td></tr>
                </table>
            </div>
        </div>
    </div>
</div>
@if($invoice->description)
    <div class="card" style="margin-bottom:4px">
        <div class="card-header" style="padding:4px 8px;font-size:0.8rem">{{ __('messages.description') }}</div>
        <div class="card-body" style="padding:4px 8px">
            <p class="mb-0" style="font-size:0.8rem">{{ $invoice->description }}</p>
        </div>
    </div>
@endif
@if($invoice->comment)
    <div class="card" style="margin-bottom:4px">
        <div class="card-header" style="padding:4px 8px;font-size:0.8rem">{{ __('messages.comment') }}</div>
        <div class="card-body" style="padding:4px 8px">
            <p class="mb-0" style="font-size:0.8rem">{{ $invoice->comment }}</p>
        </div>
    </div>
@endif
<div class="card" style="margin-bottom:4px">
    <div class="card-header" style="padding:4px 8px;font-size:0.8rem">{{ __('messages.service_changes') }}</div>
    <div class="card-body" style="padding:4px 8px">
        <table class="table table-sm mb-0" style="font-size:0.8rem">
            <tr><th style="width:150px">{{ __('messages.dl_added') }}</th><td>{{ $invoice->dl_added ? number_format($invoice->dl_added / 1024 / 1024, 2) . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.ul_added') }}</th><td>{{ $invoice->ul_added ? number_format($invoice->ul_added / 1024 / 1024, 2) . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.total_added') }}</th><td>{{ $invoice->total_added ? number_format($invoice->total_added / 1024 / 1024, 2) . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.time_added') }}</th><td>{{ $invoice->time_added ? $invoice->time_added . ' ' . __('messages.min') : '-' }}</td></tr>
            <tr><th>{{ __('messages.days_added') }}</th><td>{{ $invoice->days_added ?? '-' }}</td></tr>
            <tr><th>{{ __('messages.new_dl_limit') }}</th><td>{{ $invoice->new_dl_limit ? $invoice->new_dl_limit . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.new_ul_limit') }}</th><td>{{ $invoice->new_ul_limit ? $invoice->new_ul_limit . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.new_total_limit') }}</th><td>{{ $invoice->new_total_limit ? $invoice->new_total_limit . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.new_expiration') }}</th><td>{{ $invoice->new_expiration ? $invoice->new_expiration->format('Y-m-d H:i') : '-' }}</td></tr>
            <tr><th>{{ __('messages.new_online_time') }}</th><td>{{ $invoice->new_online_time ?? '-' }}</td></tr>
        </table>
    </div>
</div>
@endsection
