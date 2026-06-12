<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <link rel="icon" type="image/png" href="{{ asset('images/favicon.png') }}">
    <title>@yield('title', 'Admin') - {{ config('app.name', 'RadiusManager') }}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    @php
        $themeColor = App\Models\Setting::where('setting', 'theme_color')->value('value') ?? '#4f8ef7';
        $bgColor = App\Models\Setting::where('setting', 'bg_color')->value('value') ?? '#1a1d23';
        $sidebarColor = App\Models\Setting::where('setting', 'sidebar_color')->value('value') ?? '#22252b';
        $cardColor = App\Models\Setting::where('setting', 'card_color')->value('value') ?? '#22252b';
        $textColor = App\Models\Setting::where('setting', 'text_color')->value('value') ?? '#e0e0e0';
        $companyName = App\Models\Setting::where('setting', 'company_name')->value('value') ?? config('app.name', 'RadiusManager');
    @endphp
    <style>
        :root {
            --theme: {{ $themeColor }};
            --bg-color: {{ $bgColor }};
            --sidebar-color: {{ $sidebarColor }};
            --card-color: {{ $cardColor }};
            --text-color: {{ $textColor }};
        }
        body {
            background: var(--bg-color);
            color: var(--text-color);
            font-family: 'Times New Roman', Times, serif;
            font-size: 0.85rem;
        }
        .sidebar {
            background: var(--sidebar-color);
            min-height: calc(100vh - 50px);
            flex: 0 0 175px;
            width: 175px;
        }
        .sidebar .nav-link {
            color: var(--text-color);
            padding: 0.35rem 0.75rem;
            font-size: 0.82rem;
            border-left: 3px solid transparent;
        }
        .sidebar .nav-link:hover, .sidebar .nav-link.active {
            color: #fff;
            background: rgba(255,255,255,0.08);
        }
        .sidebar .nav-link i {
            margin-right: 0.4rem;
            font-size: 0.9rem;
        }
        .sidebar .nav-section {
            margin-top: 0.8rem;
        }
        .sidebar .nav-section {
            color: #6b7280;
            font-size: 0.65rem;
            text-transform: uppercase;
            letter-spacing: 0.06rem;
            padding: 0.3rem 0.7rem 0.1rem;
        }
        .sidebar .collapse .nav-link {
            padding-left: 2rem;
            font-size: 0.85rem;
        }
        .sidebar .nav-section {
            color: var(--text-muted);
            font-size: 0.7rem;
            text-transform: uppercase;
            font-weight: 700;
            letter-spacing: 0.3px;
            padding: 0.4rem 0.75rem 0.2rem;
        }
        .main-content {
            padding: 0.5rem;
        }
        .card {
            background: var(--card-color);
            border: 1px solid rgba(128,128,128,0.15);
            border-radius: 0.4rem;
        }
        .card-body {
            background: var(--card-color);
            padding: 0.6rem;
        }
        .card-header {
            background: rgba(255,255,255,0.04);
            border-bottom: 1px solid rgba(128,128,128,0.15);
            color: var(--text-color);
            font-weight: 600;
            padding: 0.4rem 0.6rem;
        }
        .card-footer {
            padding: 0.4rem 0.6rem;
        }
        .table {
            color: var(--text-color);
            margin-bottom: 0;
        }
        .table > :not(caption) > * > * {
            border-bottom-color: rgba(128,128,128,0.15);
            background: transparent;
        }
        .table > thead {
            background: rgba(255,255,255,0.04);
        }
        .table > thead > tr > th {
            color: #a0a5b0;
            font-weight: 600;
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 0.03rem;
            text-decoration: underline;
            text-underline-offset: 4px;
            text-decoration-color: rgba(128,128,128,0.3);
            border-bottom: none;
            padding: 0.45rem 0.6rem;
        }
        .table > tbody > tr > td {
            padding: 0.3rem 0.4rem;
            font-size: 0.85rem;
        }
        .table-col-sno { width:30px; text-align:center; }
        .table-col-owner { width:90px; }
        .table-col-status { width:80px; text-align:center; }
        .table-col-actions { width:120px; text-align:center; white-space:nowrap; }
        .table-col-sort { cursor:pointer; user-select:none; }
        .table-col-sort:hover { color: var(--theme); }
        .form-control, .form-select {
            background: var(--bg-color);
            border: 1px solid rgba(128,128,128,0.15);
            color: var(--text-color);
            border-radius: 0.3rem;
            padding: 0.25rem 0.4rem;
            font-size: 0.85rem;
        }
        .form-control:focus, .form-select:focus {
            background: var(--bg-color);
            border-color: var(--theme);
            color: var(--text-color);
            box-shadow: 0 0 0 0.2rem rgba(79, 142, 247, 0.15);
        }
        .form-control::placeholder {
            color: #6b7280;
        }
        .form-label {
            color: #a0a5b0;
            font-size: 0.8rem;
            font-weight: 500;
            margin-bottom: 0.15rem;
        }
        .form-control, .form-select {
            background: var(--bg-color);
            border: 1px solid rgba(128,128,128,0.15);
            color: var(--text-color);
            border-radius: 0.3rem;
            padding: 0.25rem 0.4rem;
            font-size: 0.85rem;
        }
        .btn {
            padding: 0.25rem 0.5rem;
            font-size: 0.85rem;
        }
        .btn-primary {
            background: var(--theme);
            border-color: var(--theme);
        }
        .btn-primary:hover {
            background: var(--theme);
            border-color: var(--theme);
            filter: brightness(1.1);
        }
        .btn-outline-secondary {
            color: #a0a5b0;
            border-color: rgba(128,128,128,0.25);
        }
        .btn-outline-secondary:hover {
            background: rgba(255,255,255,0.08);
            color: #fff;
        }
        .btn-danger {
            background: #dc3545;
            border-color: #dc3545;
        }
        .btn-warning {
            color: var(--bg-color);
        }
        .page-link {
            background: var(--card-color);
            border-color: rgba(128,128,128,0.15);
            color: #a0a5b0;
        }
        .page-link:hover {
            background: rgba(255,255,255,0.08);
            border-color: rgba(128,128,128,0.15);
            color: #fff;
        }
        .page-item.active .page-link {
            background: var(--theme);
            border-color: var(--theme);
            color: #fff;
        }
        .page-item.disabled .page-link {
            background: var(--bg-color);
            border-color: rgba(128,128,128,0.15);
            color: #6b7280;
        }
        .badge-success {
            background: #1b8a4a;
            color: #fff;
        }
        .badge-danger {
            background: #b02a37;
            color: #fff;
        }
        .badge-warning {
            background: #cc9a2a;
            color: #1a1d23;
        }
        .badge-info {
            background: #1f6f8f;
            color: #fff;
        }
        .alert {
            padding: 0.35rem 0.5rem;
            margin-bottom: 0.3rem;
        }
        .alert-success {
            background: #0f3b24;
            border-color: #1b8a4a;
            color: #a3d9b1;
        }
        .alert-danger {
            background: #3b1a1f;
            border-color: #b02a37;
            color: #e8a4a4;
        }
        .text-muted {
            color: #6b7280 !important;
        }
        .table-warning > :not(caption) > * > * {
            background: rgba(204, 154, 42, 0.2) !important;
            color: #f0d68a !important;
        }
        .table-danger > :not(caption) > * > * {
            background: rgba(176, 42, 55, 0.25) !important;
            color: #e8a4a4 !important;
        }
        .table-info > :not(caption) > * > * {
            background: rgba(31, 111, 143, 0.25) !important;
            color: #a8d4e6 !important;
        }
        .dropdown-menu {
            background: var(--card-color);
            border-color: rgba(128,128,128,0.15);
        }
        .dropdown-item {
            color: var(--text-color);
        }
        .dropdown-item:hover {
            background: rgba(255,255,255,0.08);
            color: #fff;
        }
        .nav-tabs .nav-link {
            color: #a0a5b0;
            border: none;
        }
        .nav-tabs .nav-link.active {
            color: var(--theme);
            background: transparent;
            border-bottom: 2px solid var(--theme);
        }
        .nav-tabs .nav-link:hover {
            color: #fff;
            border-bottom: 2px solid rgba(128,128,128,0.25);
        }
        ::-webkit-scrollbar {
            width: 8px;
        }
        ::-webkit-scrollbar-track {
            background: var(--bg-color);
        }
        ::-webkit-scrollbar-thumb {
            background: rgba(128,128,128,0.2);
            border-radius: 4px;
        }
        ::-webkit-scrollbar-thumb:hover {
            background: rgba(128,128,128,0.3);
        }
        .sidebar .collapse .nav-link {
            padding-left: 1.8rem;
            font-size: 0.78rem;
        }
        .sidebar .nav-link-toggle {
            cursor: pointer;
        }
        .sidebar .nav-link-toggle .bi-chevron-down {
            transition: transform 0.2s ease;
        }
        .sidebar .nav-link-toggle[aria-expanded="true"] .bi-chevron-down {
            transform: rotate(180deg);
        }
        .top-header {
            background: var(--sidebar-color);
            border-bottom: 1px solid rgba(128,128,128,0.15);
            padding: 0 1.2rem;
        }
        .top-header a {
            padding: 0;
            margin: 0;
            line-height: 0;
        }
        .top-header a img {
            display: block;
        }
        .top-header .dropdown-toggle {
            background: transparent;
            border: none;
            color: var(--text-color);
        }
        .top-header .dropdown-toggle:hover {
            color: #fff;
        }
        .top-header .dropdown-toggle::after {
            display: none;
        }
        .top-header .dropdown-menu {
            background: var(--card-color);
            border-color: rgba(128,128,128,0.15);
        }
        .top-header .dropdown-menu {
            min-width: 160px;
            z-index: 9999;
        }
        .top-header .dropdown-item {
            color: var(--text-color);
            padding: 0.35rem 1rem;
            white-space: nowrap;
        }
        .top-header .dropdown-item:hover {
            background: rgba(255,255,255,0.08);
            color: #fff;
        }
        .page-header, h4.fw-bold, .d-flex.justify-content-between.align-items-center.mb-4 {
            margin-bottom: 0.4rem !important;
        }
        .modal-body .mb-3 {
            margin-bottom: 0.4rem !important;
        }
        .card.border-0.shadow-sm .card-header.py-3 {
            padding: 0.35rem 0.6rem !important;
        }
        .form-label.required::after {
            content: " *";
            color: #dc3545;
        }
        .form-check-label.required::after {
            content: " *";
            color: #dc3545;
        }
    </style>
</head>
<body>
    <div class="top-header d-flex align-items-center justify-content-between">
        <div class="d-flex align-items-center gap-3">
            <a href="{{ route('admin.dashboard') }}" style="margin:0;padding:0;line-height:0;display:inline-block">
                <img src="{{ asset('images/logo.png') }}" alt="{{ $companyName }}" height="55" style="margin:0;padding:0;display:block">
            </a>
            <div class="text-light d-flex flex-column" style="line-height:1.3">
                <div class="fw-semibold" style="font-size:0.85rem;color:#fff">
                    @php $mgr = auth('manager')->user(); @endphp
                    @if($mgr->photo)
                        <img src="{{ asset('storage/' . $mgr->photo) }}" alt="" class="rounded-circle me-1" style="width:24px;height:24px;object-fit:cover">
                    @else
                        <span class="rounded-circle d-inline-flex align-items-center justify-content-center me-1" style="width:24px;height:24px;background:var(--theme);color:#fff;font-size:0.7rem;font-weight:600">{{ strtoupper(substr($mgr->firstname ?: $mgr->managername, 0, 1)) }}</span>
                    @endif
                    {{ __('messages.hello') }}, {{ $mgr->firstname ?: $mgr->managername }}!
                    @php $h = (int)now()->format('H'); @endphp
                    @if($h < 12) {{ __('messages.good_morning') }}
                    @elseif($h < 17) {{ __('messages.good_afternoon') }}
                    @else {{ __('messages.good_evening') }}
                    @endif
                </div>
                <div class="d-flex align-items-center gap-2" style="font-size:0.72rem;color:#b0b5c0">
                    <span><i class="bi bi-calendar3 me-1"></i>{{ now()->format('D, M d, Y') }}</span>
                    <span class="border-start border-secondary ps-2"><i class="bi bi-clock me-1"></i><span id="headerClock">{{ now()->format('H:i:s') }}</span></span>
                </div>
            </div>
        </div>
        <div class="d-flex align-items-center gap-3">
            <div class="dropdown">
                <button class="btn btn-sm btn-outline-light dropdown-toggle d-flex align-items-center gap-1" type="button" data-bs-toggle="dropdown" aria-expanded="false" title="{{ __('messages.change_language') }}">
                    <i class="bi bi-globe2 fs-6"></i>
                </button>
                <ul class="dropdown-menu dropdown-menu-end">
                    <li><a class="dropdown-item" href="{{ url('locale/en') }}">{{ __('messages.english') }}</a></li>
                    <li><a class="dropdown-item" href="{{ url('locale/ne') }}">{{ __('messages.nepali') }}</a></li>
                </ul>
            </div>
            @if(auth('manager')->user()->access_invoices && auth('manager')->user()->list_services)
            <a href="{{ route('admin.receipts.index') }}" class="text-decoration-none text-light position-relative" title="Receipt Verification">
                <i class="bi bi-file-earmark-image fs-5"></i>
                @php $pendingReceipts = \App\Models\ManagerTransaction::where('status', 'pending')->where('amount', '>', 0)->count(); @endphp
                @if($pendingReceipts > 0)
                    <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="font-size:0.6rem;">{{ $pendingReceipts }}</span>
                @endif
            </a>
            @endif
            <a href="{{ route('admin.notifications.index') }}" class="text-decoration-none text-light position-relative" title="Notifications">
                <i class="bi bi-bell fs-5"></i>
                @php $pendingNotifications = \App\Models\NotificationLog::where('status', 'pending')->count(); @endphp
                @if($pendingNotifications > 0)
                    <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="font-size:0.6rem;">{{ $pendingNotifications }}</span>
                @endif
            </a>
            @if(!auth('manager')->user()->list_services)
            <a href="#" class="btn btn-sm btn-outline-light" title="Top Up" data-bs-toggle="modal" data-bs-target="#topupModal"><i class="bi bi-plus-circle"></i> Top Up</a>
            @endif
            <div class="dropdown">
                <button class="dropdown-toggle d-flex align-items-center gap-2" type="button" data-bs-toggle="dropdown" aria-expanded="false">
                    @php $mgr = auth('manager')->user(); @endphp
                    @if($mgr->photo)
                        <img src="{{ asset('storage/' . $mgr->photo) }}" alt="" class="rounded-circle" style="width:28px;height:28px;object-fit:cover">
                    @else
                        <span class="rounded-circle d-inline-flex align-items-center justify-content-center" style="width:28px;height:28px;background:var(--theme);color:#fff;font-size:0.75rem;font-weight:600">{{ strtoupper(substr($mgr->firstname ?: $mgr->managername, 0, 1)) }}</span>
                    @endif
                    <span class="small">{{ $mgr->firstname ?: $mgr->managername }}</span>
                    <i class="bi bi-chevron-down small"></i>
                </button>
                <ul class="dropdown-menu dropdown-menu-end">
                    <li><a class="dropdown-item" href="{{ route('admin.manager-portal.dashboard') }}"><i class="bi bi-person-circle me-2"></i>{{ __('messages.profile') }}</a></li>
                    <li><hr class="dropdown-divider"></li>
                    <li>
                        <form method="POST" action="{{ route('admin.logout') }}">
                            @csrf
                            <button type="submit" class="dropdown-item text-danger"><i class="bi bi-box-arrow-right me-2"></i>{{ __('messages.logout') }}</button>
                        </form>
                    </li>
                </ul>
            </div>
        </div>
    </div>
    <div class="container-fluid">
        <div class="row">
            <div class="col-md-2 px-0 sidebar">
                <nav class="nav flex-column">
                    <a class="nav-link" href="{{ route('admin.dashboard') }}"><i class="bi bi-speedometer2"></i>{{ __('messages.dashboard') }}</a>
                </nav>
                <nav class="nav flex-column">
                    <a class="nav-link nav-link-toggle" data-bs-toggle="collapse" href="#sub-billing" role="button" aria-expanded="false">
                        <i class="bi bi-people"></i> {{ __('nav.billing_users') }} <i class="bi bi-chevron-down float-end"></i>
                    </a>
                    <div class="collapse" id="sub-billing">
                        <a class="nav-link" href="{{ route('admin.users.index') }}"><i class="bi bi-person"></i>{{ __('nav.users') }}</a>
                        @if(auth('manager')->user()->list_services)
                        <a class="nav-link" href="{{ route('admin.services.index') }}"><i class="bi bi-tag"></i>{{ __('nav.services') }}</a>
                        @endif
                        <a class="nav-link" href="{{ route('admin.user-groups.index') }}"><i class="bi bi-layers"></i>{{ __('nav.user_groups') }}</a>
                        <a class="nav-link" href="{{ route('admin.invoices.index') }}"><i class="bi bi-receipt"></i>{{ __('nav.invoices') }}</a>
                        @if(auth('manager')->user()->list_managers)
                        <a class="nav-link" href="{{ route('admin.bank-settings.index') }}"><i class="bi bi-bank"></i>{{ __('nav.bank_settings') }}</a>
                        @endif
                    </div>
                </nav>
                @if(auth('manager')->user()->maintain_aps || auth('manager')->user()->manage_olts)
                <nav class="nav flex-column">
                    <a class="nav-link nav-link-toggle" data-bs-toggle="collapse" href="#sub-network" role="button" aria-expanded="false">
                        <i class="bi bi-hdd-network"></i> {{ __('nav.network') }} <i class="bi bi-chevron-down float-end"></i>
                    </a>
                    <div class="collapse" id="sub-network">
                        <a class="nav-link" href="{{ route('admin.nas.index') }}"><i class="bi bi-hdd-rack"></i>{{ __('nav.nas_devices') }}</a>
                        <a class="nav-link" href="{{ route('admin.ap.index') }}"><i class="bi bi-wifi"></i>{{ __('nav.ap') }}</a>
                        <a class="nav-link" href="{{ route('admin.cmts.index') }}"><i class="bi bi-router"></i>{{ __('nav.cmts') }}</a>
                        <a class="nav-link" href="{{ route('admin.olts.index') }}"><i class="bi bi-hdd-stack"></i>{{ __('nav.olts') }}</a>
                        <a class="nav-link" href="{{ route('admin.ip-pools.index') }}"><i class="bi bi-diagram-3"></i>{{ __('nav.ip_pools') }}</a>
                    </div>
                </nav>
                @endif
                <nav class="nav flex-column">
                    <a class="nav-link nav-link-toggle" data-bs-toggle="collapse" href="#sub-cards" role="button" aria-expanded="false">
                        <i class="bi bi-card-list"></i> {{ __('nav.cards_vouchers') }} <i class="bi bi-chevron-down float-end"></i>
                    </a>
                    <div class="collapse" id="sub-cards">
                        <a class="nav-link" href="{{ route('admin.card-series.index') }}"><i class="bi bi-layers"></i>{{ __('nav.card_series') }}</a>
                        <a class="nav-link" href="{{ route('admin.refill-cards.index') }}"><i class="bi bi-card-checklist"></i>{{ __('nav.refill_cards') }}</a>
                        <a class="nav-link" href="{{ route('admin.classic-cards.index') }}"><i class="bi bi-card-list"></i>{{ __('nav.classic_cards') }}</a>
                    </div>
                </nav>
                @if(auth('manager')->user()->list_services)
                <nav class="nav flex-column">
                    <a class="nav-link nav-link-toggle" data-bs-toggle="collapse" href="#sub-rates" role="button" aria-expanded="false">
                        <i class="bi bi-calculator"></i> {{ __('nav.billing') }} <i class="bi bi-chevron-down float-end"></i>
                    </a>
                    <div class="collapse" id="sub-rates">
                        <a class="nav-link" href="{{ route('admin.dynamic-rates.index') }}"><i class="bi bi-speedometer2"></i>{{ __('nav.dynamic_rates') }}</a>
                        <a class="nav-link" href="{{ route('admin.special-accounting.index') }}"><i class="bi bi-calculator"></i>{{ __('nav.special_accounting') }}</a>
                        <a class="nav-link" href="{{ route('admin.scheduled-services.index') }}"><i class="bi bi-calendar-event"></i>{{ __('nav.scheduled_services') }}</a>
                    </div>
                </nav>
                @endif
                @if(auth('manager')->user()->list_managers)
                <nav class="nav flex-column">
                    <a class="nav-link nav-link-toggle" data-bs-toggle="collapse" href="#sub-system" role="button" aria-expanded="false">
                        <i class="bi bi-gear"></i> {{ __('nav.system') }} <i class="bi bi-chevron-down float-end"></i>
                    </a>
                    <div class="collapse" id="sub-system">
                        <a class="nav-link" href="{{ route('admin.managers.index') }}"><i class="bi bi-person-badge"></i>{{ __('nav.managers') }}</a>
                        <a class="nav-link" href="{{ route('admin.receipts.index') }}"><i class="bi bi-file-earmark-image"></i>{{ __('nav.receipt_verification') }}</a>
                        <a class="nav-link" href="{{ route('admin.radius-config') }}"><i class="bi bi-hdd-network"></i>{{ __('nav.radius_config') }}</a>
                        <a class="nav-link" href="{{ route('admin.settings.index') }}"><i class="bi bi-palette"></i>{{ __('nav.settings') }}</a>
                    </div>
                </nav>
                @endif
                <nav class="nav flex-column">
                    <a class="nav-link nav-link-toggle" data-bs-toggle="collapse" href="#sub-reports" role="button" aria-expanded="false">
                        <i class="bi bi-graph-up"></i> {{ __('nav.reports') }} <i class="bi bi-chevron-down float-end"></i>
                    </a>
                    <div class="collapse" id="sub-reports">
                        <a class="nav-link" href="{{ route('admin.reports.traffic') }}"><i class="bi bi-graph-up"></i>{{ __('nav.traffic') }}</a>
                        <a class="nav-link" href="{{ route('admin.reports.online') }}"><i class="bi bi-wifi"></i>{{ __('nav.online_users') }}</a>
                        <a class="nav-link" href="{{ route('admin.reports.postauth') }}"><i class="bi bi-shield-check"></i>{{ __('nav.auth_log') }}</a>
                        <a class="nav-link" href="{{ route('admin.reports.syslog') }}"><i class="bi bi-journal-text"></i>{{ __('nav.syslog') }}</a>
                        <a class="nav-link" href="{{ route('admin.reports.connections') }}"><i class="bi bi-diagram-3"></i>{{ __('nav.connections') }}</a>
                        <a class="nav-link" href="{{ route('admin.notifications.index') }}"><i class="bi bi-envelope"></i>{{ __('nav.notification_log') }}</a>
                        @if(auth('manager')->user()->list_managers)
                        <a class="nav-link" href="{{ route('admin.notification-settings') }}"><i class="bi bi-gear"></i>{{ __('nav.notification_settings') }}</a>
                        <a class="nav-link" href="{{ route('admin.payment-gateways') }}"><i class="bi bi-credit-card"></i>{{ __('nav.payment_gateways') }}</a>
                        @endif
                    </div>
                </nav>
            </div>
            <div class="main-content" style="flex:1;min-width:0">
                @if(session('success'))
                    <div id="flashAlert" class="alert alert-success alert-dismissible fade show" role="alert">
                        {{ session('success') }}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close" style="filter: invert(1);"></button>
                    </div>
                @endif
                @if(session('error'))
                    <div id="flashAlert" class="alert alert-danger alert-dismissible fade show" role="alert">
                        {{ session('error') }}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close" style="filter: invert(1);"></button>
                    </div>
                @endif
                @yield('content')
            </div>
        </div>
    </div>

    <div class="modal fade" id="topupModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="bi bi-plus-circle me-2"></i>Top Up</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <form method="POST" action="{{ route('admin.manager-portal.topup') }}" enctype="multipart/form-data">
                    @csrf
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">Amount</label>
                            <input type="number" step="0.01" name="amount" class="form-control" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Payment Method</label>
                            <select name="payment_method" id="modal_payment_method" class="form-select" required>
                                <option value="">Select...</option>
                                <option value="Khalti">Khalti</option>
                                <option value="eSewa">eSewa</option>
                                <option value="Bank Transfer">Bank Transfer</option>
                            </select>
                        </div>
                        <div id="modalQrDisplay" class="mb-3 text-center" style="display:none;">
                            <img id="modalQrImage" src="" class="img-fluid" style="max-height:180px;" alt="QR Code">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Receipt (optional)</label>
                            <input type="file" name="receipt" class="form-control" accept="image/*">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary"><i class="bi bi-send"></i> Submit</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            var activeLink = document.querySelector('.sidebar .collapse .nav-link[href]');
            if (activeLink && window.location.href.indexOf(activeLink.getAttribute('href')) !== -1) {
                var collapse = activeLink.closest('.collapse');
                if (collapse) {
                    var trigger = document.querySelector('[data-bs-toggle="collapse"][href="#' + collapse.id + '"]');
                    if (trigger) {
                        new bootstrap.Collapse(collapse, { toggle: false });
                        bootstrap.Collapse.getInstance(collapse).show();
                    }
                }
            }

            var paymentSelect = document.getElementById('modal_payment_method');
            if (paymentSelect) {
                paymentSelect.addEventListener('change', function() {
                    var qrDisplay = document.getElementById('modalQrDisplay');
                    var qrImage = document.getElementById('modalQrImage');
                    var path = '';
                    switch(this.value) {
                        case 'Khalti': path = '{{ asset("images/khalti.jpg") }}'; break;
                        case 'eSewa': path = '{{ asset("images/esewa.jpg") }}'; break;
                        case 'Bank Transfer': path = '{{ asset("images/bank-transfer.jpg") }}'; break;
                        default: qrDisplay.style.display = 'none'; return;
                    }
                    qrImage.src = path;
                    qrDisplay.style.display = 'block';
        });
        document.querySelectorAll('form').forEach(function(form) {
            form.querySelectorAll('input[required], select[required], textarea[required]').forEach(function(input) {
                var label = input.closest('.col-md-4, .col-md-3, .col-md-6, .col-md-2, .col-md-8, .col-12, .col-sm-6, .mb-3, .mb-2, .row')?.querySelector('.form-label, .form-check-label');
                if (!label) label = input.previousElementSibling;
                if (label && (label.classList.contains('form-label') || label.classList.contains('form-check-label'))) {
                    label.classList.add('required');
                }
            });
            form.addEventListener('submit', function(e) {
                var valid = true;
                form.querySelectorAll('input[required], select[required], textarea[required]').forEach(function(input) {
                    input.classList.remove('is-invalid');
                    var val = input.value.trim();
                    if (input.tagName === 'SELECT' && (val === '' || val === null)) {
                        valid = false;
                        input.classList.add('is-invalid');
                    } else if (input.type === 'checkbox') {
                        return;
                    } else if (!val) {
                        valid = false;
                        input.classList.add('is-invalid');
                    }
                });
                if (!valid) e.preventDefault();
            });
        });
            }
        });
        function updateClock() {
            var now = new Date();
            var h = String(now.getHours()).padStart(2,'0');
            var m = String(now.getMinutes()).padStart(2,'0');
            var s = String(now.getSeconds()).padStart(2,'0');
            var el = document.getElementById('headerClock');
            if (el) el.textContent = h + ':' + m + ':' + s;
        }
        setInterval(updateClock, 1000);
        var fa = document.getElementById('flashAlert');
        if (fa) { setTimeout(function() { fa.classList.remove('show'); fa.classList.add('fade'); setTimeout(function() { fa.remove(); }, 300); }, 2000); }
    </script>
    @stack('scripts')
</body>
</html>
