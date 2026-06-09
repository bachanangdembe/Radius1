@extends('admin.layouts.app')
@section('title', __('messages.traffic_report'))
@php
function formatBytes($bytes) {
    if ($bytes === 0) return '0 B';
    $k = 1024;
    $sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    $i = floor(log($bytes) / log($k));
    return round($bytes / pow($k, $i), 2) . ' ' . $sizes[$i];
}
function formatDuration($secs) {
    if (!$secs) return '0s';
    $h = floor($secs / 3600);
    $m = floor(($secs % 3600) / 60);
    $s = $secs % 60;
    return ($h ? $h . 'h ' : '') . ($m ? $m . 'm ' : '') . $s . 's';
}
@endphp
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.traffic_usage_report') }}</h4>
</div>
<div class="card mb-3">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.reports.traffic') }}" class="row g-3">
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.username') }}</label>
                <input type="text" name="username" class="form-control" value="{{ request('username') }}" placeholder="{{ __('messages.search') }}...">
            </div>
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.date_from') }}</label>
                <input type="date" name="from" class="form-control" value="{{ request('from') }}">
            </div>
            <div class="col-md-3">
                <label class="form-label">{{ __('messages.date_to') }}</label>
                <input type="date" name="to" class="form-control" value="{{ request('to') }}">
            </div>
            <div class="col-md-3 d-flex align-items-end">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i> {{ __('messages.filter') }}</button>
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
                        <th>{{ __('messages.username') }}</th>
                        <th>{{ __('messages.download') }}</th>
                        <th>{{ __('messages.upload') }}</th>
                        <th>{{ __('messages.total_time') }}</th>
                        <th>{{ __('messages.sessions') }}</th>
                        <th>{{ __('messages.last_login') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @php
                        $totalDown = 0; $totalUp = 0; $totalTime = 0; $totalSessions = 0;
                    @endphp
                    @forelse($usage as $u)
                        @php
                            $totalDown += $u->total_download;
                            $totalUp += $u->total_upload;
                            $totalTime += $u->total_time;
                            $totalSessions += $u->session_count;
                        @endphp
                        <tr>
                            <td><strong>{{ $u->username }}</strong></td>
                            <td>{{ formatBytes($u->total_download) }}</td>
                            <td>{{ formatBytes($u->total_upload) }}</td>
                            <td>{{ formatDuration($u->total_time) }}</td>
                            <td>{{ $u->session_count }}</td>
                            <td>{{ $u->last_login ? $u->last_login->format('Y-m-d H:i') : '-' }}</td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="6" class="text-center text-muted py-4">{{ __('messages.no_traffic_data') }}</td>
                        </tr>
                    @endforelse
                </tbody>
                <tfoot class="table-secondary">
                    <tr>
                        <th>{{ __('messages.total') }}</th>
                        <th>{{ formatBytes($totalDown) }}</th>
                        <th>{{ formatBytes($totalUp) }}</th>
                        <th>{{ formatDuration($totalTime) }}</th>
                        <th>{{ $totalSessions }}</th>
                        <th></th>
                    </tr>
                </tfoot>
            </table>
        </div>
    </div>
    @if(method_exists($usage, 'links'))
        <div class="card-footer">{{ $usage->links() }}</div>
    @endif
</div>
@endsection
