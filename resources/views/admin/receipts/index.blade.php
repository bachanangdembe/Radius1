@extends('admin.layouts.app')
@section('title', __('messages.receipt_verification'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.receipt_verification') }}</h4>
    <div>
        <a href="{{ route('admin.receipts.index') }}" class="btn btn-sm btn-outline-secondary">{{ __('messages.all') }}</a>
        <a href="{{ route('admin.receipts.index', ['status' => 'pending']) }}" class="btn btn-sm btn-outline-warning">{{ __('messages.pending') }}</a>
        <a href="{{ route('admin.receipts.index', ['status' => 'completed']) }}" class="btn btn-sm btn-outline-success">{{ __('messages.completed') }}</a>
        <a href="{{ route('admin.receipts.index', ['status' => 'rejected']) }}" class="btn btn-sm btn-outline-danger">{{ __('messages.rejected') }}</a>
    </div>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.id') }}</th>
                        <th>{{ __('messages.manager') }}</th>
                        <th>{{ __('messages.invoice') }}</th>
                        <th>{{ __('messages.amount') }}</th>
                        <th>{{ __('messages.method') }}</th>
                        <th>{{ __('messages.receipt') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.submitted') }}</th>
                        <th>{{ __('messages.processed') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($transactions as $txn)
                        <tr>
                            <td>{{ $txn->id }}</td>
                            <td>{{ $txn->managername }}</td>
                            <td>
                                @if(isset($invoiceMap[$txn->id]))
                                    <a href="{{ route('admin.invoices.show', $invoiceMap[$txn->id]->id) }}" class="text-decoration-none">{{ $invoiceMap[$txn->id]->inv_number ?? $invoiceMap[$txn->id]->id }}</a>
                                @else
                                    <span class="text-muted">-</span>
                                @endif
                            </td>
                            <td>${{ number_format($txn->amount, 2) }}</td>
                            <td>{{ $txn->payment_method }}</td>
                            <td>
                                @if($txn->receipt_path)
                                    <a href="#" data-bs-toggle="modal" data-bs-target="#receiptModal{{ $txn->id }}" class="btn btn-sm btn-outline-info"><i class="bi bi-eye"></i> {{ __('messages.view') }}</a>
                                @else
                                    <span class="text-muted">{{ __('messages.n_a') }}</span>
                                @endif
                            </td>
                            <td>
                                @if($txn->status === 'pending')
                                    <span class="badge badge-warning">{{ __('messages.pending') }}</span>
                                @elseif($txn->status === 'completed')
                                    <span class="badge badge-success">{{ __('messages.completed') }}</span>
                                @else
                                    <span class="badge badge-danger">{{ __('messages.rejected') }}</span>
                                @endif
                            </td>
                            <td>{{ $txn->created_at->format('Y-m-d H:i') }}</td>
                            <td>{{ $txn->processed_date ? $txn->processed_date->format('Y-m-d H:i') : '-' }}</td>
                            <td>
                                @if($txn->status === 'pending')
                                    <form method="POST" action="{{ route('admin.receipts.approve', $txn->id) }}" class="d-inline">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-success"><i class="bi bi-check-lg"></i></button>
                                    </form>
                                    <form method="POST" action="{{ route('admin.receipts.reject', $txn->id) }}" class="d-inline">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-danger"><i class="bi bi-x-lg"></i></button>
                                    </form>
                                @else
                                    <span class="text-muted">-</span>
                                @endif
                            </td>
                        </tr>

                        @if($txn->receipt_path)
                        <div class="modal fade" id="receiptModal{{ $txn->id }}" tabindex="-1">
                            <div class="modal-dialog modal-dialog-centered">
                                <div class="modal-content">
                                    <div class="modal-header">
                                        <h5 class="modal-title">{{ __('messages.receipt') }} #{{ $txn->id }}</h5>
                                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                                    </div>
                                    <div class="modal-body text-center">
                                        <img src="{{ asset('storage/' . $txn->receipt_path) }}" class="img-fluid" alt="Receipt">
                                    </div>
                                </div>
                            </div>
                        </div>
                        @endif
                    @empty
                        <tr>
                            <td colspan="10" class="text-center text-muted py-4">{{ __('messages.no_transactions_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($transactions, 'links'))
        <div class="card-footer">{{ $transactions->links() }}</div>
    @endif
</div>
@endsection
