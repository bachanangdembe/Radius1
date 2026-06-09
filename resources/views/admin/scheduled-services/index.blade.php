@extends('admin.layouts.app')
@section('title', __('messages.scheduled_services'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.scheduled_services') }}</h4>
    <a href="{{ route('admin.scheduled-services.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_schedule') }}</a>
</div>
<div class="card mb-3">
    <div class="card-body">
        <form method="GET" class="row g-2 align-items-end">
            <div class="col-md-4">
                <label class="form-label">{{ __('messages.search_by_username') }}</label>
                <input type="text" name="search" class="form-control" placeholder="{{ __('messages.username') }}..." value="{{ request('search') }}">
            </div>
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.status') }}</label>
                <select name="status" class="form-select">
                    <option value="">{{ __('messages.all') }}</option>
                    <option value="pending" {{ request('status') == 'pending' ? 'selected' : '' }}>{{ __('messages.pending') }}</option>
                    <option value="approved" {{ request('status') == 'approved' ? 'selected' : '' }}>{{ __('messages.approved') }}</option>
                    <option value="executed" {{ request('status') == 'executed' ? 'selected' : '' }}>{{ __('messages.executed') }}</option>
                    <option value="cancelled" {{ request('status') == 'cancelled' ? 'selected' : '' }}>{{ __('messages.cancelled') }}</option>
                </select>
            </div>
            <div class="col-md-2">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i> {{ __('messages.filter') }}</button>
            </div>
            <div class="col-md-2">
                <a href="{{ route('admin.scheduled-services.index') }}" class="btn btn-outline-secondary w-100">{{ __('messages.reset') }}</a>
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
                        <th>{{ __('messages.id') }}</th>
                        <th>{{ __('messages.username') }}</th>
                        <th>{{ __('messages.old_service') }}</th>
                        <th>{{ __('messages.new_service') }}</th>
                        <th>{{ __('messages.requested_on') }}</th>
                        <th>{{ __('messages.scheduled_to') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($scheduledServices as $ss)
                        <tr>
                            <td>{{ $ss->id }}</td>
                            <td><strong>{{ $ss->username }}</strong></td>
                            <td>{{ $ss->old_service }}</td>
                            <td>{{ $ss->new_service }}</td>
                            <td>{{ $ss->requested_on ? $ss->requested_on->format('Y-m-d H:i') : '-' }}</td>
                            <td>{{ $ss->scheduled_to ? $ss->scheduled_to->format('Y-m-d H:i') : '-' }}</td>
                            <td>
                                @php
                                    $badge = match($ss->status) {
                                        'pending' => 'badge-warning',
                                        'approved' => 'badge-info',
                                        'executed' => 'badge-success',
                                        'cancelled' => 'badge-danger',
                                        default => 'badge-secondary'
                                    };
                                @endphp
                                <span class="badge {{ $badge }}">{{ ucfirst($ss->status) }}</span>
                            </td>
                            <td>
                                <a href="{{ route('admin.scheduled-services.show', $ss->id) }}" class="btn btn-sm btn-outline-info" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.scheduled-services.edit', $ss->id) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                @if($ss->status == 'pending')
                                    <form method="POST" action="{{ route('admin.scheduled-services.approve', $ss->id) }}" class="d-inline">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-outline-success" title="{{ __('messages.approve') }}"><i class="bi bi-check-lg"></i></button>
                                    </form>
                                    <form method="POST" action="{{ route('admin.scheduled-services.cancel', $ss->id) }}" class="d-inline">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.cancel') }}" onclick="return confirm('{{ __('messages.cancel_scheduled_confirm') }}')"><i class="bi bi-x-lg"></i></button>
                                    </form>
                                @endif
                                @if($ss->status == 'approved')
                                    <form method="POST" action="{{ route('admin.scheduled-services.execute', $ss->id) }}" class="d-inline">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-outline-success" title="{{ __('messages.execute') }}"><i class="bi bi-play-fill"></i></button>
                                    </form>
                                @endif
                                <form method="POST" action="{{ route('admin.scheduled-services.destroy', $ss->id) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_scheduled_confirm', ['id' => $ss->id]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="text-center text-muted py-4">{{ __('messages.no_scheduled_services_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($scheduledServices, 'links'))
        <div class="card-footer">
            {{ $scheduledServices->links() }}
        </div>
    @endif
</div>
@endsection
