@extends('admin.layouts.app')
@section('title', __('messages.refill_cards'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.refill_cards') }}</h4>
</div>
<div class="card mb-4">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.refill-cards.index') }}" class="row g-3">
            <div class="col-md-3">
                <input type="text" name="search" class="form-control" placeholder="{{ __('messages.search_pin_series_activated_by') }}" value="{{ request('search') }}">
            </div>
            <div class="col-md-2">
                <select name="status" class="form-select">
                    <option value="">{{ __('messages.all_statuses') }}</option>
                    <option value="active" {{ request('status') == 'active' ? 'selected' : '' }}>{{ __('messages.active') }}</option>
                    <option value="revoked" {{ request('status') == 'revoked' ? 'selected' : '' }}>{{ __('messages.revoked') }}</option>
                    <option value="expired" {{ request('status') == 'expired' ? 'selected' : '' }}>{{ __('messages.expired') }}</option>
                    <option value="used" {{ request('status') == 'used' ? 'selected' : '' }}>{{ __('messages.used') }}</option>
                </select>
            </div>
            <div class="col-md-2">
                <select name="series" class="form-select">
                    <option value="">{{ __('messages.all_series') }}</option>
                    @foreach($series as $s)
                        <option value="{{ $s }}" {{ request('series') == $s ? 'selected' : '' }}>{{ $s }}</option>
                    @endforeach
                </select>
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i></button>
                <a href="{{ route('admin.refill-cards.index') }}" class="btn btn-outline-secondary w-100"><i class="bi bi-x-lg"></i></a>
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
                        <th>{{ __('messages.pin') }}</th>
                        <th>{{ __('messages.series') }}</th>
                        <th>{{ __('messages.password') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.value') }}</th>
                        <th>{{ __('messages.activated_by') }}</th>
                        <th>{{ __('messages.activated_on') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($cards as $card)
                        <tr>
                            <td><code>{{ $card->pin }}</code></td>
                            <td>{{ $card->series }}</td>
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
                            <td>
                                <a href="{{ route('admin.refill-cards.card', $card->pin) }}" class="btn btn-sm btn-outline-info" title="{{ __('messages.credit_card_view') }}" target="_blank"><i class="bi bi-credit-card"></i></a>
                                <a href="{{ route('admin.refill-cards.show', $card->pin) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                @if($card->status == 'active')
                                    <form method="POST" action="{{ route('admin.refill-cards.update', $card->pin) }}" class="d-inline">
                                        @csrf
                                        @method('PUT')
                                        <input type="hidden" name="status" value="revoked">
                                        <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.revoke') }}" onclick="return confirm('{{ __('messages.revoke_card_confirm', ['pin' => $card->pin]) }}')"><i class="bi bi-x-circle"></i></button>
                                    </form>
                                @elseif($card->status == 'revoked')
                                    <form method="POST" action="{{ route('admin.refill-cards.update', $card->pin) }}" class="d-inline">
                                        @csrf
                                        @method('PUT')
                                        <input type="hidden" name="status" value="active">
                                        <button type="submit" class="btn btn-sm btn-outline-success" title="{{ __('messages.reactivate') }}" onclick="return confirm('{{ __('messages.reactivate_card_confirm', ['pin' => $card->pin]) }}')"><i class="bi bi-check-circle"></i></button>
                                    </form>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="text-center text-muted py-4">{{ __('messages.no_refill_cards_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($cards, 'links'))
        <div class="card-footer">
            {{ $cards->links() }}
        </div>
    @endif
</div>
@endsection
