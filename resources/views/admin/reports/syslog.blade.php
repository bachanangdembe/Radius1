@extends('admin.layouts.app')
@section('title', __('messages.syslog'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.system_log') }}</h4>
</div>
<div class="card mb-3">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.reports.syslog') }}" class="row g-3">
            <div class="col-md-4">
                <label class="form-label">{{ __('messages.search_by_name') }}</label>
                <input type="text" name="name" class="form-control" value="{{ request('name') }}" placeholder="{{ __('messages.name') }}...">
            </div>
            <div class="col-md-4 d-flex align-items-end">
                <button type="submit" class="btn btn-primary"><i class="bi bi-search"></i> {{ __('messages.filter') }}</button>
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
                        <th>{{ __('messages.timestamp') }}</th>
                        <th>{{ __('messages.name') }}</th>
                        <th>{{ __('messages.ip_address') }}</th>
                        <th>{{ __('messages.event') }}</th>
                        <th>{{ __('messages.data') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($logs as $log)
                        <tr>
                            <td>{{ $log->timestamp ?? $log->created_at ?? '-' }}</td>
                            <td>{{ $log->name ?? '-' }}</td>
                            <td>{{ $log->ip ?? '-' }}</td>
                            <td>{{ $log->event ?? $log->description ?? '-' }}</td>
                            <td style="max-width:300px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">{{ $log->data ?? $log->message ?? '-' }}</td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5" class="text-center text-muted py-4">{{ __('messages.no_log_entries') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($logs, 'links'))
        <div class="card-footer">{{ $logs->links() }}</div>
    @endif
</div>
@endsection
