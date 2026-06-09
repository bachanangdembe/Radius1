@extends('ucp.layouts.app')
@section('title', __('messages.dashboard'))
@section('content')
@if(session('greeting'))
    <div id="greetingAlert" class="alert alert-success alert-dismissible fade show py-2 mb-2">
        <i class="fas fa-hand-peace me-2"></i>{{ session('greeting') }}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
@endif
<div class="mb-3">

<div class="row g-2 mb-2">
    <div class="col-md-4">
        <div class="card stat-card h-100">
            <div class="card-body">
                <h5 class="card-title fw-bold mb-0">
                    <i class="fas fa-user-circle text-primary me-2"></i>{{ __('messages.welcome') }}, {{ $user->firstname ?: $user->username }}
                </h5>
                <p class="text-muted small mb-0 mt-2">
                    <i class="fas fa-id-card me-1"></i>{{ __('messages.username') }}: <strong>{{ $user->username }}</strong>
                </p>
                @if($user->company)
                    <p class="text-muted small mb-0">
                        <i class="fas fa-building me-1"></i>{{ $user->company }}
                    </p>
                @endif
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card stat-card h-100">
            <div class="card-body">
                <h5 class="card-title fw-bold mb-0">
                    <i class="fas fa-shield-alt text-primary me-2"></i>{{ __('messages.account_status') }}
                </h5>
                <p class="mb-0 mt-2">
                    @if($user->enableuser)
                        <span class="badge bg-success"><i class="fas fa-check-circle me-1"></i>{{ __('messages.enabled') }}</span>
                    @else
                        <span class="badge bg-danger"><i class="fas fa-times-circle me-1"></i>{{ __('messages.disabled') }}</span>
                    @endif
                </p>
                @if($user->expiration)
                    <p class="text-muted small mb-0 mt-1">
                        <i class="fas fa-calendar-alt me-1"></i>{{ __('messages.expires') }}: {{ $user->expiration->format('Y-m-d') }}
                    </p>
                @endif
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card stat-card h-100">
            <div class="card-body">
                <h5 class="card-title fw-bold mb-0">
                    <i class="fas fa-tag text-primary me-2"></i>{{ __('messages.service_details') }}
                </h5>
                @if($user->servicePlan)
                    <p class="mb-0 mt-2">
                        <strong>{{ $user->servicePlan->srvname }}</strong>
                    </p>
                    @if($user->servicePlan->price_gross > 0)
                        <p class="text-muted small mb-0">
                            <i class="fas fa-money-bill me-1"></i>{{ number_format($user->servicePlan->price_gross, 2) }}
                        </p>
                    @endif
                @else
                    <p class="text-muted small mb-0 mt-2">{{ __('messages.no_service_assigned') }}</p>
                @endif
            </div>
        </div>
    </div>
</div>

<div class="row g-2 mb-2">
    <div class="col-md-6 col-lg-3">
        <div class="card stat-card h-100">
            <div class="card-body text-center">
                <div class="text-muted small mb-1">{{ __('messages.download') }}</div>
                <h4 class="mb-0 fw-bold text-primary">
                    {{ $usage->total_download ? number_format($usage->total_download / 1024 / 1024 / 1024, 2) : 0 }} <small class="fs-6">GB</small>
                </h4>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-lg-3">
        <div class="card stat-card h-100">
            <div class="card-body text-center">
                <div class="text-muted small mb-1">{{ __('messages.upload') }}</div>
                <h4 class="mb-0 fw-bold text-success">
                    {{ $usage->total_upload ? number_format($usage->total_upload / 1024 / 1024 / 1024, 2) : 0 }} <small class="fs-6">GB</small>
                </h4>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-lg-3">
        <div class="card stat-card h-100">
            <div class="card-body text-center">
                <div class="text-muted small mb-1">{{ __('messages.online_time_short') }}</div>
                <h4 class="mb-0 fw-bold text-warning">
                    {{ $usage->total_time ? gmdate('H:i', $usage->total_time) : '00:00' }} <small class="fs-6">hrs</small>
                </h4>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-lg-3">
        <div class="card stat-card h-100">
            <div class="card-body text-center">
                <div class="text-muted small mb-1">{{ __('messages.sessions') }}</div>
                <h4 class="mb-0 fw-bold text-info">{{ $usage->total_sessions ?? 0 }}</h4>
            </div>
        </div>
    </div>
</div>

<div class="row g-2 mb-2">
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-header">
                <i class="fas fa-tachometer-alt me-2 text-primary"></i>{{ __('messages.traffic_usage') }}
            </div>
            <div class="card-body">
                <div class="mb-2">
                    <div class="d-flex justify-content-between small mb-1">
                        <span>{{ __('messages.download') }}</span>
                        <span>
                            {{ $usage->total_download ? number_format($usage->total_download / 1024 / 1024 / 1024, 2) : 0 }} GB
                            @if($user->dl_limit)
                                / {{ $user->dl_limit }} MB
                            @endif
                        </span>
                    </div>
                    <div class="progress" style="height:8px">
                        @php
                            $dlPercent = $user->dl_limit > 0 ? min(100, ($usage->total_download / 1024 / 1024) / $user->dl_limit * 100) : 0;
                        @endphp
                        <div class="progress-bar bg-primary" style="width: {{ $dlPercent }}%"></div>
                    </div>
                </div>
                <div class="mb-2">
                    <div class="d-flex justify-content-between small mb-1">
                        <span>{{ __('messages.upload') }}</span>
                        <span>
                            {{ $usage->total_upload ? number_format($usage->total_upload / 1024 / 1024 / 1024, 2) : 0 }} GB
                            @if($user->ul_limit)
                                / {{ $user->ul_limit }} MB
                            @endif
                        </span>
                    </div>
                    <div class="progress" style="height:8px">
                        @php
                            $ulPercent = $user->ul_limit > 0 ? min(100, ($usage->total_upload / 1024 / 1024) / $user->ul_limit * 100) : 0;
                        @endphp
                        <div class="progress-bar bg-success" style="width: {{ $ulPercent }}%"></div>
                    </div>
                </div>
                <div>
                    <div class="d-flex justify-content-between small mb-1">
                        <span>{{ __('messages.online_time_short') }}</span>
                        <span>
                            {{ $usage->total_time ? gmdate('H:i:s', $usage->total_time) : '00:00:00' }}
                            @if($user->online_time_limit)
                                / {{ $user->online_time_limit }} min
                            @endif
                        </span>
                    </div>
                    <div class="progress" style="height:8px">
                        @php
                            $timePercent = $user->online_time_limit > 0 ? min(100, ($usage->total_time / 60) / $user->online_time_limit * 100) : 0;
                        @endphp
                        <div class="progress-bar bg-warning" style="width: {{ $timePercent }}%"></div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-header">
                <i class="fas fa-history me-2 text-primary"></i>{{ __('messages.last_session') }}
            </div>
            <div class="card-body">
                @if($lastSession)
                    <table class="table table-sm mb-0">
                        <tr>
                            <th class="ps-0" style="width:120px">{{ __('messages.start') }}</th>
                            <td>{{ $lastSession->acctstarttime ? $lastSession->acctstarttime->format('Y-m-d H:i') : '-' }}</td>
                        </tr>
                        <tr>
                            <th class="ps-0">{{ __('messages.stop') }}</th>
                            <td>{{ $lastSession->acctstoptime ? $lastSession->acctstoptime->format('Y-m-d H:i') : '-' }}</td>
                        </tr>
                        <tr>
                            <th class="ps-0">{{ __('messages.duration') }}</th>
                            <td>{{ $lastSession->acctsessiontime ? gmdate('H:i:s', $lastSession->acctsessiontime) : '-' }}</td>
                        </tr>
                        <tr>
                            <th class="ps-0">{{ __('messages.download') }}</th>
                            <td>{{ $lastSession->acctinputoctets ? number_format($lastSession->acctinputoctets / 1024 / 1024, 2) : 0 }} MB</td>
                        </tr>
                        <tr>
                            <th class="ps-0">{{ __('messages.upload') }}</th>
                            <td>{{ $lastSession->acctoutputoctets ? number_format($lastSession->acctoutputoctets / 1024 / 1024, 2) : 0 }} MB</td>
                        </tr>
                        <tr>
                            <th class="ps-0">{{ __('messages.nas_ip') }}</th>
                            <td>{{ $lastSession->nasipaddress ?? '-' }}</td>
                        </tr>
                    </table>
                @else
                    <p class="text-muted small mb-0"><i class="fas fa-info-circle me-1"></i>{{ __('messages.no_session_history') }}</p>
                @endif
            </div>
        </div>
    </div>
</div>

@push('scripts')
<script>
    var ga = document.getElementById('greetingAlert');
    if (ga) { setTimeout(function() { ga.classList.remove('show'); ga.classList.add('fade'); setTimeout(function() { ga.remove(); }, 300); }, 2000); }
</script>
@endpush
@endsection
