@extends('admin.layouts.app')

@section('title', __('messages.dashboard'))

@section('content')
    @if(session('greeting'))
        <div id="greetingAlert" class="alert alert-success alert-dismissible fade show py-2 mb-2">
            <i class="bi bi-hand-thumbs-up me-2"></i>{{ session('greeting') }}
            <button type="button" class="btn-close" data-bs-dismiss="alert" style="filter:invert(1)"></button>
        </div>
    @endif
    <div class="row g-2 mb-2">
        <a href="{{ route('admin.users.index') }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.total_users') }}</span>
                        <i class="bi bi-people text-primary fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold">{{ $stats['total_users'] }}</h3>
                </div>
            </div>
        </a>
        <a href="{{ route('admin.users.index') }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.enabled') }}</span>
                        <i class="bi bi-check-circle text-success fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold text-success">{{ $stats['enabled_users'] }}</h3>
                </div>
            </div>
        </a>
        <a href="{{ route('admin.users.index', ['status' => 'disabled']) }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.disabled') }}</span>
                        <i class="bi bi-x-circle text-danger fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold text-danger">{{ $stats['disabled_users'] }}</h3>
                </div>
            </div>
        </a>
        <a href="{{ route('admin.users.index', ['status' => 'expired']) }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.expired') }}</span>
                        <i class="bi bi-clock text-warning fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold text-warning">{{ $stats['expired_users'] }}</h3>
                </div>
            </div>
        </a>
        <a href="{{ route('admin.reports.online') }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.online') }}</span>
                        <i class="bi bi-wifi text-info fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold text-info">{{ $stats['online_users'] }}</h3>
                </div>
            </div>
        </a>
        <a href="{{ route('admin.users.index') }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.new_today') }}</span>
                        <i class="bi bi-person-plus text-primary fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold">{{ $stats['new_today'] }}</h3>
                </div>
            </div>
        </a>
        <a href="{{ route('admin.invoices.index') }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.invoices') }}</span>
                        <i class="bi bi-file-text text-secondary fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold">{{ $stats['total_invoices'] }}</h3>
                </div>
            </div>
        </a>
        <a href="{{ route('admin.invoices.index', ['paid' => 0]) }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.unpaid') }}</span>
                        <i class="bi bi-exclamation-triangle text-danger fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold text-danger">{{ $stats['unpaid_invoices'] }}</h3>
                </div>
            </div>
        </a>
        @if(auth('manager')->user()->list_managers)
        <a href="{{ route('admin.managers.index') }}" class="col-6 col-md-4 col-lg-3 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body text-center">
                    <div class="d-flex align-items-center justify-content-between mb-1">
                        <span class="text-muted small">{{ __('messages.managers') }}</span>
                        <i class="bi bi-person-badge text-dark fs-4" style="opacity:0.5"></i>
                    </div>
                    <h3 class="mb-0 fw-bold">{{ $stats['total_managers'] }}</h3>
                </div>
            </div>
        </a>
        @endif
    </div>

    <div class="row g-2 mb-2">
        <a href="{{ route('admin.users.create') }}" class="col-6 col-md-6 col-lg-4 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100 border-start border-4 border-success">
                <div class="card-body d-flex align-items-center gap-2">
                    <div class="rounded-circle bg-success bg-opacity-10 p-2">
                        <i class="bi bi-person-plus-fill text-success fs-4"></i>
                    </div>
                    <div>
                        <h6 class="mb-1 fw-bold">{{ __('messages.new_user') }}</h6>
                        <span class="text-muted small">{{ __('messages.create_user') }}</span>
                    </div>
                </div>
            </div>
        </a>
        <a href="{{ route('admin.users.index') }}" class="col-6 col-md-6 col-lg-4 col-xl text-decoration-none">
            <div class="card border-0 shadow-sm h-100 border-start border-4 border-info">
                <div class="card-body d-flex align-items-center gap-3">
                    <div class="rounded-circle bg-info bg-opacity-10 p-3">
                        <i class="bi bi-search text-info fs-4"></i>
                    </div>
                    <div>
                        <h6 class="mb-1 fw-bold">{{ __('messages.search') }} {{ __('messages.users') }}</h6>
                        <span class="text-muted small">{{ __('messages.search_username_name_email') }}</span>
                    </div>
                </div>
            </div>
        </a>
    </div>

    <div class="card border-0 shadow-sm">
        <div class="card-header bg-white border-bottom py-1">
            <h5 class="mb-0 fw-bold fs-6"><i class="bi bi-bar-chart me-2 text-primary"></i>Monthly Bandwidth Usage</h5>
        </div>
        <div class="card-body">
            <canvas id="usageChart" height="100"></canvas>
        </div>
    </div>
@endsection

@push('scripts')
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    (function() {
        var days = @json($monthlyUsage->pluck('day'));
        var download = @json($monthlyUsage->pluck('download'));
        var upload = @json($monthlyUsage->pluck('upload'));

        function formatBytes(bytes) {
            if (bytes === 0) return '0 B';
            var k = 1024;
            var sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
            var i = Math.floor(Math.log(bytes) / Math.log(k));
            return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
        }

        new Chart(document.getElementById('usageChart'), {
            type: 'bar',
            data: {
                labels: days,
                datasets: [{
                    label: 'Download',
                    data: download,
                    backgroundColor: 'rgba(56, 189, 248, 0.6)',
                    borderColor: 'rgba(56, 189, 248, 1)',
                    borderWidth: 1,
                    borderRadius: 4
                }, {
                    label: 'Upload',
                    data: upload,
                    backgroundColor: 'rgba(34, 197, 94, 0.6)',
                    borderColor: 'rgba(34, 197, 94, 1)',
                    borderWidth: 1,
                    borderRadius: 4
                }]
            },
            options: {
                responsive: true,
                plugins: {
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                return context.dataset.label + ': ' + formatBytes(context.parsed.y);
                            }
                        }
                    },
                    legend: {
                        position: 'top',
                        labels: { usePointStyle: true }
                    }
                },
                scales: {
                    x: {
                        title: { display: true, text: 'Day of Month', font: { weight: 'bold' } }
                    },
                    y: {
                        title: { display: true, text: 'Traffic', font: { weight: 'bold' } },
                        ticks: {
                            callback: function(value) { return formatBytes(value); }
                        }
                    }
                }
            }
        });
    })();
    var ga = document.getElementById('greetingAlert');
    if (ga) { setTimeout(function() { ga.classList.remove('show'); ga.classList.add('fade'); setTimeout(function() { ga.remove(); }, 300); }, 2000); }
</script>
@endpush
