@extends('admin.layouts.app')
@section('title', __('messages.notification_log'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.notification_log') }}</h4>
    <a href="{{ route('admin.notifications.create') }}" class="btn btn-primary"><i class="bi bi-send"></i> {{ __('messages.send_notification') }}</a>
</div>
<div class="card mb-4">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.notifications.index') }}" class="row g-3">
            <div class="col-md-4">
                    <label class="form-label">{{ __('messages.search_by_recipient') }}</label>
                <input type="text" name="search" class="form-control" placeholder="{{ __('messages.email_or_phone_placeholder') }}" value="{{ request('search') }}">
            </div>
            <div class="col-md-2 d-flex align-items-end">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i> {{ __('messages.search') }}</button>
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
                        <th style="width: 1rem"><input type="checkbox" id="select-all"></th>
                        <th>{{ __('messages.type') }}</th>
                        <th>{{ __('messages.recipient') }}</th>
                        <th>{{ __('messages.subject') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.sent_at') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($notifications as $n)
                        <tr>
                            <td><input type="checkbox" class="row-check" value="{{ $n->id }}"></td>
                            <td>
                                @if($n->type === 'email')
                                    <span class="badge badge-info"><i class="bi bi-envelope"></i> {{ __('messages.email') }}</span>
                                @else
                                    <span class="badge badge-warning"><i class="bi bi-chat-dots"></i> {{ __('messages.sms') }}</span>
                                @endif
                            </td>
                            <td>{{ $n->recipient }}</td>
                            <td>{{ $n->subject ?? '-' }}</td>
                            <td>
                                @if($n->status === 'sent')
                                    <span class="badge badge-success">{{ __('messages.sent') }}</span>
                                @elseif($n->status === 'failed')
                                    <span class="badge badge-danger">{{ __('messages.failed') }}</span>
                                @else
                                    <span class="badge badge-warning">{{ __('messages.pending') }}</span>
                                @endif
                            </td>
                            <td>{{ $n->sent_at ? $n->sent_at->format('Y-m-d H:i') : '-' }}</td>
                            <td>
                                <a href="{{ route('admin.notifications.show', $n->id) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="text-center text-muted py-4">{{ __('messages.no_notifications_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($notifications, 'links'))
        <div class="card-footer">
            {{ $notifications->links() }}
        </div>
    @endif
</div>
@endsection
@push('scripts')
<script>
document.getElementById('select-all')?.addEventListener('change', function(e) {
    document.querySelectorAll('.row-check').forEach(cb => cb.checked = e.target.checked);
});
</script>
@endpush
