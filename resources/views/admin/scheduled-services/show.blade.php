@extends('admin.layouts.app')
@section('title', __('messages.scheduled_service') . ' #' . $scheduledService->id)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.scheduled_service') }} #{{ $scheduledService->id }}</h4>
    <div>
        <a href="{{ route('admin.scheduled-services.edit', $scheduledService->id) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.scheduled-services.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card">
    <div class="card-body">
        <table class="table table-bordered">
            <tr>
                <th style="width:200px;">{{ __('messages.id') }}</th>
                <td>{{ $scheduledService->id }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.username') }}</th>
                <td>{{ $scheduledService->username }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.old_service') }}</th>
                <td>{{ $scheduledService->old_service }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.new_service') }}</th>
                <td>{{ $scheduledService->new_service }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.requested_on') }}</th>
                <td>{{ $scheduledService->requested_on ? $scheduledService->requested_on->format('Y-m-d H:i:s') : '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.requested_by') }}</th>
                <td>{{ $scheduledService->requested_by }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.scheduled_to') }}</th>
                <td>{{ $scheduledService->scheduled_to ? $scheduledService->scheduled_to->format('Y-m-d H:i:s') : '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.status') }}</th>
                <td>
                    @php
                        $badge = match($scheduledService->status) {
                            'pending' => 'badge-warning',
                            'approved' => 'badge-info',
                            'executed' => 'badge-success',
                            'cancelled' => 'badge-danger',
                            default => 'badge-secondary'
                        };
                    @endphp
                    <span class="badge {{ $badge }}">{{ ucfirst($scheduledService->status) }}</span>
                </td>
            </tr>
            <tr>
                <th>{{ __('messages.created_at') }}</th>
                <td>{{ $scheduledService->created_at ? $scheduledService->created_at->format('Y-m-d H:i:s') : '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.updated_at') }}</th>
                <td>{{ $scheduledService->updated_at ? $scheduledService->updated_at->format('Y-m-d H:i:s') : '-' }}</td>
            </tr>
        </table>
    </div>
</div>
<div class="mt-3 d-flex gap-2">
    @if($scheduledService->status == 'pending')
        <form method="POST" action="{{ route('admin.scheduled-services.approve', $scheduledService->id) }}">
            @csrf
            <button type="submit" class="btn btn-success"><i class="bi bi-check-lg"></i> {{ __('messages.approve') }}</button>
        </form>
        <form method="POST" action="{{ route('admin.scheduled-services.cancel', $scheduledService->id) }}">
            @csrf
            <button type="submit" class="btn btn-danger" onclick="return confirm('{{ __('messages.cancel_scheduled_confirm') }}')"><i class="bi bi-x-lg"></i> {{ __('messages.cancel') }}</button>
        </form>
    @endif
    @if($scheduledService->status == 'approved')
        <form method="POST" action="{{ route('admin.scheduled-services.execute', $scheduledService->id) }}">
            @csrf
            <button type="submit" class="btn btn-success"><i class="bi bi-play-fill"></i> {{ __('messages.execute') }}</button>
        </form>
    @endif
    <form method="POST" action="{{ route('admin.scheduled-services.destroy', $scheduledService->id) }}" onsubmit="return confirm('Delete scheduled service #{{ $scheduledService->id }}?')">
        @csrf
        @method('DELETE')
        <button type="submit" class="btn btn-outline-danger"><i class="bi bi-trash"></i> {{ __('messages.delete') }}</button>
    </form>
</div>
@endsection
