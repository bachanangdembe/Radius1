@extends('ucp.layouts.app')
@section('title', __('messages.invoice') . ' #' . ($invoice->inv_number ?? $invoice->id))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-4">
    <h4 class="mb-0 fw-bold">
        <i class="fas fa-file-invoice text-primary me-2"></i>{{ __('messages.invoice') }} #{{ $invoice->inv_number ?? $invoice->id }}
    </h4>
    <a href="{{ route('ucp.invoices') }}" class="btn btn-outline-secondary">
        <i class="fas fa-arrow-left me-1"></i>{{ __('messages.back_to_invoices') }}
    </a>
</div>

<div class="row g-4">
    <div class="col-md-6">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-info-circle me-2 text-primary"></i>{{ __('messages.invoice_info') }}
            </div>
            <div class="card-body">
                <table class="table table-sm mb-0">
                    <tr>
                        <th style="width:160px" class="ps-0">{{ __('messages.invoice_no') }}</th>
                        <td>{{ $invoice->inv_number ?? $invoice->id }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.date') }}</th>
                        <td>{{ $invoice->inv_date ? $invoice->inv_date->format('Y-m-d H:i') : $invoice->created_at->format('Y-m-d H:i') }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.status') }}</th>
                        <td>
                            @if($invoice->paid)
                                <span class="badge badge-paid"><i class="fas fa-check-circle me-1"></i>{{ __('messages.paid') }}</span>
                            @else
                                <span class="badge badge-unpaid"><i class="fas fa-clock me-1"></i>{{ __('messages.unpaid') }}</span>
                            @endif
                        </td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.payment_mode') }}</th>
                        <td>{{ $invoice->paymode ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.transaction_id') }}</th>
                        <td>{{ $invoice->gw_transaction_id ?? '-' }}</td>
                    </tr>
                </table>
            </div>
        </div>
        @if($invoice->description)
            <div class="card mt-4">
                <div class="card-header">
                    <i class="fas fa-align-left me-2 text-primary"></i>{{ __('messages.description') }}
                </div>
                <div class="card-body">
                    <p class="mb-0">{{ $invoice->description }}</p>
                </div>
            </div>
        @endif
    </div>
    <div class="col-md-6">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-receipt me-2 text-primary"></i>{{ __('messages.pricing') }}
            </div>
            <div class="card-body">
                <table class="table table-sm mb-0">
                    <tr>
                        <th style="width:160px" class="ps-0">{{ __('messages.price_net') }}</th>
                        <td>{{ number_format($invoice->price_net, 2) }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.vat_percent') }}</th>
                        <td>{{ number_format($invoice->vat_percent, 2) }}%</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.vat_amount') }}</th>
                        <td>{{ number_format($invoice->vat, 2) }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.price_gross') }}</th>
                        <td><strong>{{ number_format($invoice->price_gross, 2) }}</strong></td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.balance') }}</th>
                        <td>{{ $invoice->balance ? number_format($invoice->balance, 2) : '-' }}</td>
                    </tr>
                </table>
            </div>
        </div>
        <div class="card mt-4">
            <div class="card-header">
                <i class="fas fa-user me-2 text-primary"></i>{{ __('messages.customer_info') }}
            </div>
            <div class="card-body">
                <table class="table table-sm mb-0">
                    <tr>
                        <th style="width:160px" class="ps-0">{{ __('messages.full_name') }}</th>
                        <td>{{ $invoice->fullname ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.address') }}</th>
                        <td>{{ $invoice->address ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.city') }}</th>
                        <td>{{ $invoice->city ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.state') }}</th>
                        <td>{{ $invoice->state ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.zip') }}</th>
                        <td>{{ $invoice->zip ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="ps-0">{{ __('messages.country') }}</th>
                        <td>{{ $invoice->country ?? '-' }}</td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
