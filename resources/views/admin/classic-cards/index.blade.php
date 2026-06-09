@extends('admin.layouts.app')
@section('title', __('messages.classic_cards'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.classic_cards') }}</h4>
    <a href="{{ route('admin.classic-cards.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_classic_card') }}</a>
</div>
<div class="card mb-4">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.classic-cards.index') }}" class="row g-3">
            <div class="col-md-4">
                <input type="text" name="search" class="form-control" placeholder="{{ __('messages.search_by_pin_or_service') }}" value="{{ request('search') }}">
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i> {{ __('messages.search') }}</button>
                <a href="{{ route('admin.classic-cards.index') }}" class="btn btn-outline-secondary w-100"><i class="bi bi-x-lg"></i></a>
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
                        <th>{{ __('messages.password') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.value') }}</th>
                        <th>{{ __('messages.service') }}</th>
                        <th>{{ __('messages.valid_till') }}</th>
                        <th>{{ __('messages.activated') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($cards as $card)
                        <tr>
                            <td><code>{{ $card->pin }}</code></td>
                            <td><code>{{ Str::mask($card->password, '*', 0, max(0, strlen($card->password) - 3)) }}</code></td>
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
                            <td>{{ $card->gross_value ? number_format($card->gross_value, 2) : '-' }}</td>
                            <td>{{ $card->servicename ?? '-' }}</td>
                            <td>{{ $card->valid_till ?? '-' }}</td>
                            <td>{{ $card->activated_on ?? '-' }}</td>
                            <td>
                                <a href="{{ route('admin.classic-cards.show', $card->pin) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.classic-cards.edit', $card->pin) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.classic-cards.destroy', $card->pin) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_classic_card_confirm', ['pin' => $card->pin]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="text-center text-muted py-4">{{ __('messages.no_classic_cards_found') }}</td>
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
