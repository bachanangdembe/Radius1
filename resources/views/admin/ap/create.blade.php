@extends('admin.layouts.app')
@section('title', __('messages.create_access_point'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.create_access_point') }}</h4>
    <a href="{{ route('admin.ap.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.ap.store') }}">
    @csrf
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.access_point_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.ap_name') }}</label>
                    <input type="text" name="apname" class="form-control @error('apname') is-invalid @enderror" value="{{ old('apname') }}" required maxlength="64">
                    @error('apname')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.ip_address') }}</label>
                    <input type="text" name="apipaddress" class="form-control @error('apipaddress') is-invalid @enderror" value="{{ old('apipaddress') }}" placeholder="0.0.0.0">
                    @error('apipaddress')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.access_mode') }}</label>
                    <select name="accessmode" class="form-select @error('accessmode') is-invalid @enderror">
                        <option value="">{{ __('messages.select_option') }}</option>
                        <option value="SNMP" {{ old('accessmode') == 'SNMP' ? 'selected' : '' }}>SNMP</option>
                        <option value="MT API" {{ old('accessmode') == 'MT API' ? 'selected' : '' }}>MT API</option>
                    </select>
                    @error('accessmode')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.snmp_community') }}</label>
                    <input type="text" name="snmp_community" class="form-control" value="{{ old('snmp_community') }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.api_username') }}</label>
                    <input type="text" name="apiusername" class="form-control" value="{{ old('apiusername') }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.api_password') }}</label>
                    <input type="password" name="apipassword" class="form-control">
                </div>
                <div class="col-md-12">
                    <label class="form-label">{{ __('messages.description') }}</label>
                    <textarea name="description" class="form-control @error('description') is-invalid @enderror" rows="2">{{ old('description') }}</textarea>
                    @error('description')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <div class="form-check form-switch">
                        <input type="hidden" name="enable" value="0">
                        <input type="checkbox" name="enable" class="form-check-input" value="1" {{ old('enable') ? 'checked' : '' }} id="enable">
                        <label class="form-check-label" for="enable">{{ __('messages.enable') }}</label>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.create_access_point') }}</button>
        <a href="{{ route('admin.ap.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
