@extends('admin.layouts.app')
@section('title', __('messages.authentication_log'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.radius_authentication_log') }}</h4>
</div>
<div class="card mb-3">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.reports.postauth') }}" class="row g-3">
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.username') }}</label>
                <input type="text" name="username" class="form-control" value="{{ request('username') }}" placeholder="{{ __('messages.username') }}...">
            </div>
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.reply') }}</label>
                <select name="reply" class="form-select">
                    <option value="">{{ __('messages.all') }}</option>
                    <option value="Access-Accept" {{ request('reply') === 'Access-Accept' ? 'selected' : '' }}>{{ __('messages.accept') }}</option>
                    <option value="Access-Reject" {{ request('reply') === 'Access-Reject' ? 'selected' : '' }}>{{ __('messages.reject') }}</option>
                </select>
            </div>
            <div class="col-md-3 d-flex align-items-end">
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
                        <th>{{ __('messages.username') }}</th>
                        <th>{{ __('messages.reply') }}</th>
                        <th>{{ __('messages.nas_ip') }}</th>
                        <th>{{ __('messages.called_station_id') }}</th>
                        <th>{{ __('messages.calling_station_id') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($logs as $log)
                        <tr>
                            <td>{{ $log->authdate ?? $log->created_at ?? '-' }}</td>
                            <td><strong>{{ $log->username }}</strong></td>
                            <td>
                                @if($log->reply === 'Access-Accept')
                                    <span class="badge badge-success">{{ __('messages.accept') }}</span>
                                @elseif($log->reply === 'Access-Reject')
                                    <span class="badge badge-danger">{{ __('messages.reject') }}</span>
                                @else
                                    <span class="badge badge-info">{{ $log->reply }}</span>
                                @endif
                            </td>
                            <td>{{ $log->nasipaddress ?? '-' }}</td>
                            <td>{{ $log->calledstationid ?? '-' }}</td>
                            <td>{{ $log->callingstationid ?? '-' }}</td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="6" class="text-center text-muted py-4">{{ __('messages.no_authentication_logs') }}</td>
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
