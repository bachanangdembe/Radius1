@extends('ucp.layouts.app')
@section('title', __('messages.invoices'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-2">
    <h4 class="mb-0 fw-bold">
        <i class="fas fa-file-invoice text-primary me-2"></i>{{ __('messages.my_invoices') }}
    </h4>
</div>

<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.invoice_no') }}</th>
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
                            <td>{{ $inv->inv_number ?? $inv->id }}</td>
                            <td>{{ $inv->inv_date ? $inv->inv_date->format('Y-m-d') : $inv->created_at->format('Y-m-d') }}</td>
                            <td>{{ Str::limit($inv->description, 50) ?? '-' }}</td>
                            <td>{{ number_format($inv->price_gross, 2) }}</td>
                            <td>
                                @if($inv->paid)
                                    <span class="badge badge-paid"><i class="fas fa-check-circle me-1"></i>{{ __('messages.paid') }}</span>
                                @else
                                    <span class="badge badge-unpaid"><i class="fas fa-clock me-1"></i>{{ __('messages.unpaid') }}</span>
                                @endif
                            </td>
                            <td>
                                <div class="d-flex gap-1">
                                    <a href="{{ route('ucp.invoice-show', $inv->id) }}" class="btn btn-sm btn-outline-primary">
                                        <i class="fas fa-eye me-1"></i>{{ __('messages.view') }}
                                    </a>
                                    @if(!$inv->paid)
                                        <button type="button" class="btn btn-sm btn-success pay-khalti-btn"
                                            data-invoice-id="{{ $inv->id }}"
                                            data-amount="{{ $inv->total * 100 }}"
                                            data-description="{{ $inv->description ?? 'Invoice #'.$inv->id }}">
                                            <i class="fas fa-credit-card me-1"></i>{{ __('messages.pay') }}
                                        </button>
                                    @endif
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="6" class="text-center text-muted py-4">{{ __('messages.no_invoices_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($invoices, 'links'))
        <div class="card-footer bg-white">
            {{ $invoices->links() }}
        </div>
    @endif
</div>
@endsection

@push('scripts')
<script src="https://khalti.s3.ap-south-1.amazonaws.com/KPG/dist/2020.12.17.0.0.0/khalti-checkout.iffe.js"></script>
<script>
document.querySelectorAll('.pay-khalti-btn').forEach(function(btn) {
    btn.addEventListener('click', function() {
        var invoiceId = this.dataset.invoiceId;
        var amount = this.dataset.amount;
        var description = this.dataset.description;
        var payUrl = '{{ route("ucp.payment.khalti.initiate") }}';

        fetch(payUrl, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': '{{ csrf_token() }}' },
            body: JSON.stringify({ invoice_id: invoiceId })
        })
        .then(function(r) { return r.json(); })
        .then(function(data) {
            var config = {
                publicKey: '{{ \App\Models\Setting::where("setting","payment_khalti_public_key")->value("value") ?? "" }}',
                productIdentity: String(invoiceId),
                productName: description,
                productUrl: window.location.href,
                eventHandler: {
                    onSuccess: function(payload) {
                        fetch('{{ route("payment.khalti.verify") }}', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': '{{ csrf_token() }}' },
                            body: JSON.stringify({ token: payload.token, amount: amount, invoice_id: invoiceId })
                        })
                        .then(function(r) { return r.json(); })
                        .then(function(res) {
                            if (res.success) { location.reload(); }
                            else { alert(res.message); }
                        });
                    },
                    onError: function(error) { console.error(error); }
                },
                paymentPreference: ["KHALTI", "EBANKING", "MOBILE_BANKING", "CONNECT_IPS", "SCT"],
                amount: amount
            };
            var checkout = new KhaltiCheckout(config);
            checkout.show();
        });
    });
});
</script>
@endpush
