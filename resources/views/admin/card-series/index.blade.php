@extends('admin.layouts.app')
@section('title', __('messages.card_series'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.card_series') }}</h4>
    <a href="{{ route('admin.card-series.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_card_series') }}</a>
</div>
<div class="card mb-4">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.card-series.index') }}" class="row g-3">
            <div class="col-md-4">
                <input type="text" name="search" class="form-control" placeholder="{{ __('messages.search_by_series_or_service') }}" value="{{ request('search') }}">
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i> {{ __('messages.search') }}</button>
                <a href="{{ route('admin.card-series.index') }}" class="btn btn-outline-secondary w-100"><i class="bi bi-x-lg"></i></a>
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
                        <th>{{ __('messages.series') }}</th>
                        <th>{{ __('messages.type') }}</th>
                        <th>{{ __('messages.quantity') }}</th>
                        <th>{{ __('messages.value') }}</th>
                        <th>{{ __('messages.valid_till') }}</th>
                        <th>{{ __('messages.generated_on') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($series as $s)
                        <tr>
                            <td><strong>{{ $s->series }}</strong></td>
                            <td>
                                @if($s->cardtype == 'refill')
                                    <span class="badge badge-info">{{ __('messages.refill') }}</span>
                                @elseif($s->cardtype == 'classic')
                                    <span class="badge badge-warning">{{ __('messages.classic') }}</span>
                                @else
                                    <span class="badge badge-secondary">{{ $s->cardtype ?? __('messages.n_a') }}</span>
                                @endif
                            </td>
                            <td>{{ $s->quantity }}</td>
                            <td>{{ number_format($s->gross_value, 2) }}</td>
                            <td>{{ $s->valid_till ?? '-' }}</td>
                            <td>{{ $s->created_at ? $s->created_at->format('Y-m-d H:i') : '-' }}</td>
                            <td>
                                <a href="{{ route('admin.card-series.show', $s->series) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.card-series.edit', $s->series) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.card-series.destroy', $s->series) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_series_confirm', ['series' => $s->series]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="text-center text-muted py-4">{{ __('messages.no_card_series_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($series, 'links'))
        <div class="card-footer">
            {{ $series->links() }}
        </div>
    @endif
</div>
@endsection
