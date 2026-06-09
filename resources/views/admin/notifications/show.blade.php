@extends('admin.layouts.app')
@section('title', __('messages.notification') . ' #' . $notification->id)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.notification') }} #{{ $notification->id }}</h4>
    <a href="{{ route('admin.notifications.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
<div class="card mb-4">
    <div class="card-body">
        <table class="table table-borderless mb-0">
            <tr>
                <th class="text-muted" style="width: 15%">{{ __('messages.id') }}</th>
                <td><strong>#{{ $notification->id }}</strong></td>
            </tr>
            <tr>
                <th class="text-muted">{{ __('messages.type') }}</th>
                <td>
                    @if($notification->type === 'email')
                        <span class="badge badge-info"><i class="bi bi-envelope"></i> {{ __('messages.email') }}</span>
                    @else
                        <span class="badge badge-warning"><i class="bi bi-chat-dots"></i> {{ __('messages.sms') }}</span>
                    @endif
                </td>
            </tr>
            <tr>
                <th class="text-muted">{{ __('messages.recipient') }}</th>
                <td>{{ $notification->recipient }}</td>
            </tr>
            <tr>
                <th class="text-muted">{{ __('messages.subject') }}</th>
                <td>{{ $notification->subject ?? '-' }}</td>
            </tr>
            <tr>
                <th class="text-muted">{{ __('messages.status') }}</th>
                <td>
                    @if($notification->status === 'sent')
                        <span class="badge badge-success">{{ __('messages.sent') }}</span>
                    @elseif($notification->status === 'failed')
                        <span class="badge badge-danger">{{ __('messages.failed') }}</span>
                    @else
                        <span class="badge badge-warning">{{ __('messages.pending') }}</span>
                    @endif
                </td>
            </tr>
            <tr>
                <th class="text-muted">{{ __('messages.sent_at') }}</th>
                <td>{{ $notification->sent_at ? $notification->sent_at->format('Y-m-d H:i:s') : '-' }}</td>
            </tr>
            <tr>
                <th class="text-muted">{{ __('messages.created_at') }}</th>
                <td>{{ $notification->created_at ? $notification->created_at->format('Y-m-d H:i:s') : '-' }}</td>
            </tr>
            <tr>
                <th class="text-muted">{{ __('messages.updated_at') }}</th>
                <td>{{ $notification->updated_at ? $notification->updated_at->format('Y-m-d H:i:s') : '-' }}</td>
            </tr>
        </table>
    </div>
</div>
<div class="card">
    <div class="card-header">{{ __('messages.message') }}</div>
    <div class="card-body">
        <pre class="mb-0 text-white" style="white-space: pre-wrap;">{{ $notification->message }}</pre>
    </div>
</div>
@endsection
