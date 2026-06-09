@extends('admin.layouts.app')
@section('title', __('messages.card_series') . ': ' . $series->series)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.card_series') }}: {{ $series->series }}</h4>
    <div class="d-flex gap-2">
        <a href="{{ route('admin.card-series.print-cards', $series->series) }}" class="btn btn-outline-info" target="_blank"><i class="bi bi-credit-card"></i> {{ __('messages.print_all_cards') }}</a>
        <a href="{{ route('admin.card-series.edit', $series->series) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.card-series.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card mb-4">
    <div class="card-body">
        <div class="row g-4">
            <div class="col-md-6">
                <table class="table table-borderless mb-0">
                    <tr>
                        <th class="text-muted" style="width: 40%">{{ __('messages.series') }}</th>
                        <td><strong>{{ $series->series }}</strong></td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.card_type') }}</th>
                        <td>
                            @if($series->cardtype == 'refill')
                                <span class="badge badge-info">{{ __('messages.refill') }}</span>
                            @elseif($series->cardtype == 'classic')
                                <span class="badge badge-warning">{{ __('messages.classic') }}</span>
                            @else
                                {{ $series->cardtype ?? '-' }}
                            @endif
                        </td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.quantity') }}</th>
                        <td>{{ $series->quantity }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.gross_value') }}</th>
                        <td>{{ number_format($series->gross_value, 2) }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.valid_till') }}</th>
                        <td>{{ $series->valid_till ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.service_name') }}</th>
                        <td>{{ $series->servicename ?? '-' }}</td>
                    </tr>
                </table>
            </div>
            <div class="col-md-6">
                <table class="table table-borderless mb-0">
                    <tr>
                        <th class="text-muted" style="width: 40%">{{ __('messages.dl_limit') }}</th>
                        <td>{{ $series->dl_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.ul_limit') }}</th>
                        <td>{{ $series->ul_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.total_limit') }}</th>
                        <td>{{ $series->total_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.online_time_limit') }}</th>
                        <td>{{ $series->online_time_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.available_time') }}</th>
                        <td>{{ $series->available_time ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.simuse') }}</th>
                        <td>{{ $series->simuse ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.sms_verify') }}</th>
                        <td>{{ $series->sms_verify ? __('messages.yes') : __('messages.no') }}</td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>
<div class="card">
    <div class="card-header d-flex justify-content-between align-items-center">
        <span>{{ __('messages.refill_cards') }} ({{ $series->refillCards->count() }})</span>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.pin') }}</th>
                        <th>{{ __('messages.password') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.value') }}</th>
                        <th>{{ __('messages.activated_by') }}</th>
                        <th>{{ __('messages.activated_on') }}</th>
                        <th>{{ __('messages.valid_till') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($series->refillCards as $card)
                        <tr>
                            <td><code>{{ $card->pin }}</code></td>
                            <td><code>{{ $card->password }}</code></td>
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
                            <td>{{ number_format($card->gross_value, 2) }}</td>
                            <td>{{ $card->activated_by ?? '-' }}</td>
                            <td>{{ $card->activated_on ?? '-' }}</td>
                            <td>{{ $card->valid_till ?? '-' }}</td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="text-center text-muted py-4">{{ __('messages.no_cards_in_series') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection
