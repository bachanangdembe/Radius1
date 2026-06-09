@extends('admin.layouts.app')
@section('title', __('messages.edit_bank_setting'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_bank_setting') }}: {{ $bankSetting->bank_name }}</h4>
    <a href="{{ route('admin.bank-settings.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.bank-settings.update', $bankSetting->id) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.bank_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.bank_name') }}</label>
                    <input type="text" name="bank_name" class="form-control @error('bank_name') is-invalid @enderror" value="{{ old('bank_name', $bankSetting->bank_name) }}" required maxlength="255">
                    @error('bank_name')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.account_name') }}</label>
                    <input type="text" name="account_name" class="form-control @error('account_name') is-invalid @enderror" value="{{ old('account_name', $bankSetting->account_name) }}" required maxlength="255">
                    @error('account_name')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.account_number') }}</label>
                    <input type="text" name="account_number" class="form-control @error('account_number') is-invalid @enderror" value="{{ old('account_number', $bankSetting->account_number) }}" required maxlength="255">
                    @error('account_number')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.branch') }}</label>
                    <input type="text" name="branch" class="form-control @error('branch') is-invalid @enderror" value="{{ old('branch', $bankSetting->branch) }}" maxlength="255">
                    @error('branch')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_bank_setting') }}</button>
        <a href="{{ route('admin.bank-settings.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
