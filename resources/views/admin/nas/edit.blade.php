@extends('admin.layouts.app')
@section('title', __('messages.edit_nas'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_nas') }}: {{ $nas->nasname }}</h4>
    <a href="{{ route('admin.nas.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.nas.update', $nas->nasname) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.nas_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.nas_name') }}</label>
                    <input type="text" class="form-control" value="{{ $nas->nasname }}" disabled>
                    <input type="hidden" name="nasname" value="{{ $nas->nasname }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.ip_address') }}</label>
                    <input type="text" name="nasipaddress" class="form-control @error('nasipaddress') is-invalid @enderror" value="{{ old('nasipaddress', $nas->nasipaddress) }}" placeholder="0.0.0.0">
                    @error('nasipaddress')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.type') }}</label>
                    <select name="type" class="form-select @error('type') is-invalid @enderror">
                        <option value="Mikrotik" {{ old('type', $nas->type) == 'Mikrotik' ? 'selected' : '' }}>Mikrotik</option>
                        <option value="StarOS" {{ old('type', $nas->type) == 'StarOS' ? 'selected' : '' }}>StarOS</option>
                        <option value="Chillispot" {{ old('type', $nas->type) == 'Chillispot' ? 'selected' : '' }}>Chillispot</option>
                        <option value="Cisco" {{ old('type', $nas->type) == 'Cisco' ? 'selected' : '' }}>Cisco</option>
                        <option value="pfSense" {{ old('type', $nas->type) == 'pfSense' ? 'selected' : '' }}>pfSense</option>
                        <option value="Custom" {{ old('type', $nas->type) == 'Custom' ? 'selected' : '' }}>{{ __('messages.custom') }}</option>
                    </select>
                    @error('type')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.secret') }}</label>
                    <input type="text" name="secret" class="form-control @error('secret') is-invalid @enderror" value="{{ old('secret', $nas->secret) }}">
                    @error('secret')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.password_keep') }}</label>
                    <input type="password" name="password" class="form-control @error('password') is-invalid @enderror">
                    @error('password')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.community_snmp') }}</label>
                    <input type="text" name="community" class="form-control" value="{{ old('community', $nas->community) }}">
                </div>
                <div class="col-md-12">
                    <label class="form-label">{{ __('messages.description') }}</label>
                    <textarea name="description" class="form-control @error('description') is-invalid @enderror" rows="2">{{ old('description', $nas->description) }}</textarea>
                    @error('description')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.api_settings') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.api_username') }}</label>
                    <input type="text" name="apiusername" class="form-control" value="{{ old('apiusername', $nas->apiusername) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.api_password_keep') }}</label>
                    <input type="password" name="apipassword" class="form-control">
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <div class="form-check form-switch">
                        <input type="hidden" name="enable_mtik_api" value="0">
                        <input type="checkbox" name="enable_mtik_api" class="form-check-input" value="1" {{ old('enable_mtik_api', $nas->enable_mtik_api) ? 'checked' : '' }} id="enable_mtik_api">
                        <label class="form-check-label" for="enable_mtik_api">{{ __('messages.enable_api') }}</label>
                    </div>
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.wifi_interface') }}</label>
                    <input type="text" name="wifi_interface" class="form-control" value="{{ old('wifi_interface', $nas->wifi_interface ?? 'wlan1') }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.cisco_bandwidth') }}</label>
                    <select name="cisco_bandwidth" class="form-select">
                        <option value="none" {{ old('cisco_bandwidth', $nas->cisco_bandwidth) == 'none' ? 'selected' : '' }}>{{ __('messages.none') }}</option>
                        <option value="both" {{ old('cisco_bandwidth', $nas->cisco_bandwidth) == 'both' ? 'selected' : '' }}>{{ __('messages.both') }}</option>
                        <option value="ingress" {{ old('cisco_bandwidth', $nas->cisco_bandwidth) == 'ingress' ? 'selected' : '' }}>{{ __('messages.ingress') }}</option>
                        <option value="egress" {{ old('cisco_bandwidth', $nas->cisco_bandwidth) == 'egress' ? 'selected' : '' }}>{{ __('messages.egress') }}</option>
                    </select>
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_nas') }}</button>
        <a href="{{ route('admin.nas.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
