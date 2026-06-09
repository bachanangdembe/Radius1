@extends('admin.layouts.app')
@section('title', __('messages.invoices'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.invoices') }}</h4>
    @if(auth('manager')->user()->edit_invoices)
    <a href="{{ route('admin.invoices.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_invoice') }}</a>
    @endif
</div>
<div class="card mb-4">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.invoices.index') }}" class="row g-3">
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.date_from') }}</label>
                <input type="date" name="date_from" class="form-control" value="{{ request('date_from') }}">
            </div>
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.date_to') }}</label>
                <input type="date" name="date_to" class="form-control" value="{{ request('date_to') }}">
            </div>
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.username') }}</label>
                <input type="text" name="username" class="form-control" placeholder="{{ __('messages.search_by_username') }}" value="{{ request('username') }}">
            </div>
            <div class="col-md-2">
                <label class="form-label">{{ __('messages.status') }}</label>
                <select name="paid" class="form-select">
                    <option value="">{{ __('messages.all') }}</option>
                    <option value="1" {{ request('paid') == '1' ? 'selected' : '' }}>{{ __('messages.paid') }}</option>
                    <option value="0" {{ request('paid') == '0' ? 'selected' : '' }}>{{ __('messages.unpaid') }}</option>
                </select>
            </div>
            <div class="col-md-1 d-flex align-items-end">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i></button>
            </div>
        </form>
    </div>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.invoice_no') }}</th>
                        <th>{{ __('messages.username') }}</th>
                        <th>{{ __('messages.manager') }}</th>
                        <th>{{ __('messages.date') }}</th>
                        <th>{{ __('messages.description') }}</th>
                        <th>{{ __('messages.amount') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($invoices as $inv)
                        <tr>
                            <td><a href="{{ route('admin.invoices.show', $inv->id) }}" class="text-decoration-none">{{ $inv->inv_number ?? $inv->id }}</a></td>
                            <td>{{ $inv->username ?? '-' }}</td>
                            <td>{{ $inv->managername ?? '-' }}</td>
                            <td>{{ $inv->inv_date ? $inv->inv_date->format('Y-m-d') : '-' }}</td>
                            <td>{{ Str::limit($inv->description, 50) ?? '-' }}</td>
                            <td>{{ number_format($inv->price_gross, 2) }}</td>
                            <td>
                                @if($inv->paid)
                                    <span class="badge badge-success">{{ __('messages.paid') }}</span>
                                @else
                                    <span class="badge badge-warning">{{ __('messages.unpaid') }}</span>
                                @endif
                            </td>
                            <td>
                                <a href="{{ route('admin.invoices.show', $inv->id) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.invoices.download', $inv->id) }}" class="btn btn-sm btn-outline-info" title="{{ __('messages.download') }}" target="_blank"><i class="bi bi-download"></i></a>
                                @if(auth('manager')->user()->edit_invoices)
                                @if(!$inv->paid)
                                    <form method="POST" action="{{ route('admin.invoices.update', $inv->id) }}" class="d-inline">
                                        @csrf
                                        @method('PUT')
                                        <input type="hidden" name="paid" value="1">
                                        <button type="submit" class="btn btn-sm btn-outline-success" title="{{ __('messages.mark_as_paid') }}" onclick="return confirm('{{ __('messages.mark_invoice_as_paid_confirm', ['id' => $inv->inv_number ?? $inv->id]) }}')"><i class="bi bi-check-lg"></i></button>
                                    </form>
                                @endif
                                <form method="POST" action="{{ route('admin.invoices.destroy', $inv->id) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_invoice_confirm', ['id' => $inv->inv_number ?? $inv->id]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="text-center text-muted py-4">{{ __('messages.no_invoices_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($invoices, 'links'))
        <div class="card-footer">
            {{ $invoices->links() }}
        </div>
    @endif
</div>
@endsection
