@extends('admin.layouts.app')
@section('title', __('messages.invoice_details'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.invoice') }} #{{ $invoice->inv_number ?? $invoice->id }}</h4>
    <div>
        @if(!$invoice->paid)
            <form method="POST" action="{{ route('admin.invoices.update', $invoice->id) }}" class="d-inline">
                @csrf
                @method('PUT')
                <input type="hidden" name="paid" value="1">
                <button type="submit" class="btn btn-success" onclick="return confirm('{{ __('messages.mark_as_paid_question') }}')"><i class="bi bi-check-lg"></i> {{ __('messages.mark_as_paid') }}</button>
            </form>
        @endif
        @if(auth('manager')->user()->edit_invoices)
        <form method="POST" action="{{ route('admin.invoices.destroy', $invoice->id) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_invoice_confirm', ['id' => $invoice->inv_number ?? $invoice->id]) }}')">
            @csrf
            @method('DELETE')
            <button type="submit" class="btn btn-danger"><i class="bi bi-trash"></i> {{ __('messages.delete') }}</button>
        </form>
        @endif
        <a href="{{ route('admin.invoices.download', $invoice->id) }}" class="btn btn-outline-info" target="_blank"><i class="bi bi-download"></i> {{ __('messages.download') }}</a>
        <a href="{{ route('admin.invoices.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="row">
    <div class="col-md-6">
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.invoice_info') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th style="width:180px">{{ __('messages.invoice_no') }}</th><td>{{ $invoice->inv_number ?? $invoice->id }}</td></tr>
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
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.pricing') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th style="width:180px">{{ __('messages.price_net') }}</th><td>{{ number_format($invoice->price_net, 2) }}</td></tr>
                    <tr><th>{{ __('messages.vat_percent') }}</th><td>{{ number_format($invoice->vat_percent, 2) }}%</td></tr>
                    <tr><th>{{ __('messages.vat_amount') }}</th><td>{{ number_format($invoice->vat, 2) }}</td></tr>
                    <tr><th>{{ __('messages.price_gross') }}</th><td><strong>{{ number_format($invoice->price_gross, 2) }}</strong></td></tr>
                    <tr><th>{{ __('messages.balance') }}</th><td>{{ $invoice->balance ? number_format($invoice->balance, 2) : '-' }}</td></tr>
                </table>
            </div>
        </div>
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.customer_info') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th style="width:180px">{{ __('messages.full_name') }}</th><td>{{ $invoice->fullname ?? '-' }}</td></tr>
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
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.description') }}</div>
        <div class="card-body">
            <p class="mb-0">{{ $invoice->description }}</p>
        </div>
    </div>
@endif
@if($invoice->comment)
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.comment') }}</div>
        <div class="card-body">
            <p class="mb-0">{{ $invoice->comment }}</p>
        </div>
    </div>
@endif
<div class="card mb-4">
    <div class="card-header">{{ __('messages.service_changes') }}</div>
    <div class="card-body">
        <table class="table table-sm">
            <tr><th style="width:180px">{{ __('messages.dl_added') }}</th><td>{{ $invoice->dl_added ? number_format($invoice->dl_added / 1024 / 1024, 2) . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.ul_added') }}</th><td>{{ $invoice->ul_added ? number_format($invoice->ul_added / 1024 / 1024, 2) . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.total_added') }}</th><td>{{ $invoice->total_added ? number_format($invoice->total_added / 1024 / 1024, 2) . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.time_added') }}</th><td>{{ $invoice->time_added ? $invoice->time_added . ' ' . __('messages.min') : '-' }}</td></tr>
            <tr><th>{{ __('messages.days_added') }}</th><td>{{ $invoice->days_added ?? '-' }}</td></tr>
            <tr><th>{{ __('messages.new_dl_limit') }}</th><td>{{ $invoice->new_dl_limit ? $invoice->new_dl_limit . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.new_ul_limit') }}</th><td>{{ $invoice->new_ul_limit ? $invoice->new_ul_limit . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.new_total_limit') }}</th><td>{{ $invoice->new_total_limit ? $invoice->new_total_limit . ' ' . __('messages.mb') : '-' }}</td></tr>
            <tr><th>{{ __('messages.new_expiration') }}</th><td>{{ $invoice->new_expiration ? $invoice->new_expiration->format('Y-m-d') : '-' }}</td></tr>
            <tr><th>{{ __('messages.new_online_time') }}</th><td>{{ $invoice->new_online_time ?? '-' }}</td></tr>
        </table>
    </div>
</div>
@endsection
