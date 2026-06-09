@extends('admin.layouts.app')
@section('title', __('messages.online_users'))
@php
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
    <h4 class="mb-0">{{ __('messages.currently_online_users') }}</h4>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.username') }}</th>
                        <th>{{ __('messages.nas_ip') }}</th>
                        <th>{{ __('messages.framed_ip') }}</th>
                        <th>{{ __('messages.session_time') }}</th>
                        <th>{{ __('messages.start_time') }}</th>
                        <th>{{ __('messages.calling_station_id') }}</th>
                        <th>{{ __('messages.action') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($sessions as $s)
                        <tr>
                            <td><strong>{{ $s->username }}</strong></td>
                            <td>{{ $s->nasipaddress ?? '-' }}</td>
                            <td>{{ $s->framedipaddress ?? '-' }}</td>
                            <td>{{ formatDuration($s->acctsessiontime) }}</td>
                            <td>{{ $s->acctstarttime ? $s->acctstarttime->format('Y-m-d H:i:s') : '-' }}</td>
                            <td>{{ $s->callingstationid ?? '-' }}</td>
                            <td>
                                @php
                                    $nasDevice = $s->nasipaddress ? \App\Models\Nas::where('nasipaddress', $s->nasipaddress)->orWhere('nasname', $s->nasipaddress)->first() : null;
                                @endphp
                                @if($nasDevice && $nasDevice->enable_mtik_api && auth('manager')->user()->maintain_aps)
                                    <form method="POST" action="{{ route('admin.mikrotik.disconnect-online') }}" class="d-inline" onsubmit="return confirm('{{ __('messages.disconnect_confirm', ['username' => $s->username]) }}')">
                                        @csrf
                                        <input type="hidden" name="user" value="{{ $s->username }}">
                                        <input type="hidden" name="nas_id" value="{{ $nasDevice->nasname }}">
                                        <button type="submit" class="btn btn-sm btn-danger" title="{{ __('messages.disconnect') }}"><i class="bi bi-power"></i></button>
                                    </form>
                                @else
                                    <span class="text-muted">-</span>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="text-center text-muted py-4">{{ __('messages.no_online_users') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($sessions, 'links'))
        <div class="card-footer">{{ $sessions->links() }}</div>
    @endif
</div>
@endsection
