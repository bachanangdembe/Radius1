<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <link rel="icon" type="image/png" href="{{ asset('images/favicon.png') }}">
    <title>@yield('title', 'My Account') - {{ config('app.name', 'RadiusManager') }}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        body {
            background: #f5f7fa;
            font-family: 'Times New Roman', Times, serif;
        }
        .navbar {
            background: #fff;
            box-shadow: 0 1px 3px rgba(0,0,0,0.08);
            padding: 0;
        }
        .navbar-brand {
            font-weight: 700;
            color: #1a73e8;
            padding: 0 !important;
            margin: 0 !important;
        }
        .navbar-brand:hover {
            color: #1557b0;
        }
        .card {
            border: none;
            border-radius: 0.5rem;
            box-shadow: 0 1px 3px rgba(0,0,0,0.08);
        }
        .card-header {
            background: #fff;
            border-bottom: 1px solid #e9ecef;
            font-weight: 600;
            padding: 0.5rem 0.75rem;
        }
        .card-header:first-child {
            border-radius: 0.5rem 0.5rem 0 0;
        }
        .card-body {
            padding: 0.75rem;
        }
        .card-footer {
            padding: 0.5rem 0.75rem;
        }
        .table td, .table th {
            padding: 0.4rem 0.5rem;
        }
        .form-label {
            margin-bottom: 0.15rem;
            font-size: 0.875rem;
        }
        .form-control, .form-select {
            padding: 0.3rem 0.5rem;
            font-size: 0.875rem;
        }
        .btn {
            padding: 0.3rem 0.6rem;
            font-size: 0.875rem;
        }
        .alert {
            padding: 0.5rem 0.75rem;
            margin-bottom: 0.5rem;
        }
        .table > :not(caption) > * > * {
            border-bottom-color: #e9ecef;
        }
        .table > thead > tr > th {
            color: #6c757d;
            font-weight: 600;
            font-size: 0.8rem;
            text-transform: uppercase;
            letter-spacing: 0.04rem;
            border-bottom: 1px solid #e9ecef;
        }
        .btn-primary {
            background: #1a73e8;
            border-color: #1a73e8;
        }
        .btn-primary:hover {
            background: #1557b0;
            border-color: #1557b0;
        }
        .btn-outline-primary {
            color: #1a73e8;
            border-color: #1a73e8;
        }
        .btn-outline-primary:hover {
            background: #1a73e8;
            border-color: #1a73e8;
            color: #fff;
        }
        .form-control:focus, .form-select:focus {
            border-color: #1a73e8;
            box-shadow: 0 0 0 0.2rem rgba(26,115,232,0.15);
        }
        .progress {
            background: #e9ecef;
            border-radius: 0.5rem;
        }
        .progress-bar {
            border-radius: 0.5rem;
        }
        .badge-paid {
            background: #d1fae5;
            color: #065f46;
            font-weight: 500;
        }
        .badge-unpaid {
            background: #fef3c7;
            color: #92400e;
            font-weight: 500;
        }
        .stat-card {
            transition: transform 0.2s;
        }
        .stat-card:hover {
            transform: translateY(-2px);
        }
        .text-primary-dark {
            color: #1a73e8;
        }
        .page-link {
            color: #1a73e8;
        }
        .page-item.active .page-link {
            background: #1a73e8;
            border-color: #1a73e8;
        }
    </style>
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-light mb-2">
        <div class="container px-2">
            <a class="navbar-brand" href="{{ route('ucp.dashboard') }}" style="padding:0;margin:0;line-height:0">
                <img src="{{ asset('images/logo.png') }}" alt="{{ config('app.name', 'RadiusManager') }}" width="150" style="margin:0;padding:0;display:block">
            </a>
            @auth('radius-user')
            <div class="d-flex flex-column ms-2" style="line-height:1.3">
                <div class="fw-semibold" style="font-size:0.85rem;color:#333">
                    <i class="fas fa-user-circle me-1"></i>{{ __('messages.hello') }}, {{ Auth::guard('radius-user')->user()->firstname ?: __('messages.user') }}!
                    @php $h = (int)now()->format('H'); @endphp
                    @if($h < 12) {{ __('messages.good_morning') }}
                    @elseif($h < 17) {{ __('messages.good_afternoon') }}
                    @else {{ __('messages.good_evening') }}
                    @endif
                </div>
                <div class="d-flex align-items-center gap-2" style="font-size:0.72rem;color:#888">
                    <span><i class="fas fa-calendar-alt me-1"></i>{{ now()->format('D, M d, Y') }}</span>
                    <span class="border-start border-secondary ps-2"><i class="fas fa-clock me-1"></i><span id="ucpClock">{{ now()->format('H:i:s') }}</span></span>
                </div>
            </div>
            @endauth
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#ucpNavbar">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="ucpNavbar">
                <ul class="navbar-nav ms-auto align-items-lg-center">
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle" href="#" data-bs-toggle="dropdown" role="button">
                            <i class="fas fa-globe me-1"></i>{{ app()->getLocale() === 'ne' ? __('messages.nepali') : __('messages.english') }}
                        </a>
                        <ul class="dropdown-menu dropdown-menu-end">
                            <li><a class="dropdown-item" href="{{ url('locale/en') }}">{{ __('messages.english') }}</a></li>
                            <li><a class="dropdown-item" href="{{ url('locale/ne') }}">{{ __('messages.nepali') }}</a></li>
                        </ul>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="{{ route('ucp.dashboard') }}">
                            <i class="fas fa-chart-pie me-1"></i>{{ __('messages.dashboard') }}
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="{{ route('ucp.profile') }}">
                            <i class="fas fa-user me-1"></i>{{ __('messages.profile') }}
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="{{ route('ucp.router') }}">
                            <i class="fas fa-wifi me-1"></i>{{ __('messages.router') }}
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="#" data-bs-toggle="modal" data-bs-target="#payModal">
                            <i class="fas fa-credit-card me-1"></i>{{ __('messages.pay') }}
                        </a>
                    </li>
                    @auth('radius-user')
                    <li class="nav-item">
                        <form method="POST" action="{{ route('ucp.logout') }}" class="d-inline">
                            @csrf
                            <button type="submit" class="btn btn-sm btn-outline-danger">
                                <i class="fas fa-sign-out-alt me-1"></i>{{ __('messages.logout') }}
                            </button>
                        </form>
                    </li>
                    @endauth
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mb-3 px-2">
        @if(session('success'))
            <div id="flashAlert" class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="fas fa-check-circle me-2"></i>{{ session('success') }}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        @endif
        @if(session('error'))
            <div id="flashAlert" class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-circle me-2"></i>{{ session('error') }}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        @endif
        @yield('content')
    </div>

    <div class="modal fade" id="payModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-credit-card me-2"></i>{{ __('messages.pay') }}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <ul class="nav nav-tabs mb-3" id="payTabs" role="tablist">
                        <li class="nav-item" role="presentation">
                            <button class="nav-link active" id="redeem-tab" data-bs-toggle="tab" data-bs-target="#redeem" type="button" role="tab"><i class="fas fa-credit-card me-1"></i>{{ __('messages.redeem_card') }}</button>
                        </li>
                        <li class="nav-item" role="presentation">
                            <button class="nav-link" id="scan-tab" data-bs-toggle="tab" data-bs-target="#scan" type="button" role="tab"><i class="fas fa-qrcode me-1"></i>{{ __('messages.pay_by_scan') }}</button>
                        </li>
                    </ul>
                    <div class="tab-content">
                        <div class="tab-pane fade show active" id="redeem" role="tabpanel">
                            <p class="text-muted small mb-3">{{ __('messages.enter_pin_password') }}</p>
                            <form method="POST" action="{{ route('ucp.redeem-card') }}">
                                @csrf
                                <div class="mb-3">
                                    <label class="form-label">{{ __('messages.pin') }} <span class="text-danger">*</span></label>
                                    <input type="text" name="pin" class="form-control" required autocomplete="off">
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">{{ __('messages.card_password') }} <span class="text-danger">*</span></label>
                                    <input type="text" name="password" class="form-control" required autocomplete="off">
                                </div>
                                <button type="submit" class="btn btn-warning w-100"><i class="fas fa-credit-card"></i> {{ __('messages.redeem_card') }}</button>
                            </form>
                        </div>
                        <div class="tab-pane fade" id="scan" role="tabpanel">
                            <p class="text-muted small mb-3">{{ __('messages.scan_qr_pay') }}</p>
                            <div class="mb-3">
                                <label class="form-label">{{ __('messages.payment_method') }}</label>
                                <select id="ucpQrMethod" class="form-select">
                                    <option value="">{{ __('messages.select') }}</option>
                                    <option value="Khalti">Khalti</option>
                                    <option value="eSewa">eSewa</option>
                                    <option value="Bank Transfer">{{ __('messages.bank_transfer') }}</option>
                                </select>
                            </div>
                            <div id="ucpQrDisplay" class="text-center mb-3" style="display:none;">
                                <img id="ucpQrImage" src="" class="img-fluid" style="max-height:220px;" alt="QR">
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">{{ __('messages.cancel') }}</button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function updateUcpClock() {
            var now = new Date();
            var h = String(now.getHours()).padStart(2,'0');
            var m = String(now.getMinutes()).padStart(2,'0');
            var s = String(now.getSeconds()).padStart(2,'0');
            var el = document.getElementById('ucpClock');
            if (el) el.textContent = h + ':' + m + ':' + s;
        }
        setInterval(updateUcpClock, 1000);
        var fa = document.getElementById('flashAlert');
        document.addEventListener('DOMContentLoaded', function() {
            var qrSelect = document.getElementById('ucpQrMethod');
            if (qrSelect) {
                qrSelect.addEventListener('change', function() {
                    var display = document.getElementById('ucpQrDisplay');
                    var image = document.getElementById('ucpQrImage');
                    var path = '';
                    switch(this.value) {
                        case 'Khalti': path = '{{ asset("images/khalti.jpg") }}'; break;
                        case 'eSewa': path = '{{ asset("images/esewa.jpg") }}'; break;
                        case 'Bank Transfer': path = '{{ asset("images/bank-transfer.jpg") }}'; break;
                        default: display.style.display = 'none'; return;
                    }
                    image.src = path;
                    display.style.display = 'block';
                });
            }
        });
    </script>
    @stack('scripts')
</body>
</html>
