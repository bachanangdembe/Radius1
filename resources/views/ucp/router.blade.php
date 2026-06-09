@extends('ucp.layouts.app')
@section('title', __('messages.router_management'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-2">
    <h4 class="mb-0 fw-bold">
        <i class="fas fa-wifi text-primary me-2"></i>{{ __('messages.router_management') }}
    </h4>
</div>

@if(session('success'))
    <div class="alert alert-success alert-dismissible fade show py-2">{{ session('success') }}<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
@endif

@if($errors->any())
    <div class="alert alert-danger alert-dismissible fade show py-2">{{ $errors->first() }}<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
@endif

@if(!$nas)
    <div class="card">
        <div class="card-body text-center py-4">
            <i class="fas fa-exclamation-triangle text-warning fa-3x mb-2"></i>
            <p class="mb-0">{{ __('messages.no_router_found') }}</p>
        </div>
    </div>
@else
<div class="row g-2">
    <div class="col-lg-6">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-wifi me-2 text-primary"></i>{{ __('messages.change_ssid') }}
            </div>
            <div class="card-body">
                <form method="POST" action="{{ route('ucp.router.ssid') }}">
                    @csrf
                    <div class="mb-2">
                        <label for="ssid" class="form-label">{{ __('messages.wifi_ssid') }}</label>
                        <input type="text" id="ssid" name="ssid" class="form-control" maxlength="32" required>
                    </div>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-save me-1"></i>{{ __('messages.save_changes') }}
                    </button>
                </form>
            </div>
        </div>
    </div>

    <div class="col-lg-6">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-lock me-2 text-primary"></i>{{ __('messages.change_wifi_password') }}
            </div>
            <div class="card-body">
                <form method="POST" action="{{ route('ucp.router.password') }}">
                    @csrf
                    <div class="mb-2">
                        <label for="wifi_password" class="form-label">{{ __('messages.new_wifi_password') }}</label>
                        <input type="text" id="wifi_password" name="wifi_password" class="form-control" minlength="8" maxlength="64" required>
                    </div>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-key me-1"></i>{{ __('messages.change_password') }}
                    </button>
                </form>
            </div>
        </div>
    </div>

    <div class="col-12">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-power-off me-2 text-danger"></i>{{ __('messages.reboot_router') }}
            </div>
            <div class="card-body">
                <p class="text-muted">{{ __('messages.reboot_warning') }}</p>
                <form method="POST" action="{{ route('ucp.router.reboot') }}" onsubmit="return confirm('{{ __('messages.reboot_confirm') }}')">
                    @csrf
                    <button type="submit" class="btn btn-danger">
                        <i class="fas fa-sync-alt me-1"></i>{{ __('messages.reboot_router') }}
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>
@endif
@endsection
