@extends('admin.layouts.app')
@section('title', __('messages.refill_card') . ': ' . $card->pin)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.refill_card') }}: {{ $card->pin }}</h4>
    <div class="d-flex gap-2">
        <a href="{{ route('admin.refill-cards.card', $card->pin) }}" class="btn btn-outline-info" target="_blank"><i class="bi bi-credit-card"></i> {{ __('messages.credit_card_view') }}</a>
        <a href="{{ route('admin.refill-cards.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card">
    <div class="card-body">
        <div class="row g-4">
            <div class="col-md-6">
                <table class="table table-borderless mb-0">
                    <tr>
                        <th class="text-muted" style="width: 40%">{{ __('messages.pin') }}</th>
                        <td><code><strong>{{ $card->pin }}</strong></code></td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.password') }}</th>
                        <td><code>{{ $card->password }}</code></td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.series') }}</th>
                        <td>{{ $card->series }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.status') }}</th>
                        <td>
                            @if($card->status == 'active')
                                <span class="badge badge-success">{{ __('messages.active') }}</span>
                            @elseif($card->status == 'revoked')
                                <span class="badge badge-danger">{{ __('messages.revoked') }}</span>
                            @elseif($card->status == 'expired')
                                <span class="badge badge-warning">{{ __('messages.expired') }}</span>
                            @elseif($card->status == 'used')
                                <span class="badge badge-info">{{ __('messages.used') }}</span>
                            @else
                                <span class="badge badge-secondary">{{ $card->status }}</span>
                            @endif
                        </td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.gross_value') }}</th>
                        <td>{{ number_format($card->gross_value, 2) }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.valid_till') }}</th>
                        <td>{{ $card->valid_till ?? '-' }}</td>
                    </tr>
                </table>
            </div>
            <div class="col-md-6">
                <table class="table table-borderless mb-0">
                    <tr>
                        <th class="text-muted" style="width: 40%">{{ __('messages.service_name') }}</th>
                        <td>{{ $card->servicename ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.dl_limit') }}</th>
                        <td>{{ $card->dl_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.ul_limit') }}</th>
                        <td>{{ $card->ul_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.total_limit') }}</th>
                        <td>{{ $card->total_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.online_time_limit') }}</th>
                        <td>{{ $card->online_time_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.activated_by') }}</th>
                        <td>{{ $card->activated_by ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.activated_on') }}</th>
                        <td>{{ $card->activated_on ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.generated_on') }}</th>
                        <td>{{ $card->generated_on ?? '-' }}</td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
