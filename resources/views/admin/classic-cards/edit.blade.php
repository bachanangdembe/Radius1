@extends('admin.layouts.app')
@section('title', __('messages.edit_classic_card'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_classic_card') }}: {{ $card->pin }}</h4>
    <a href="{{ route('admin.classic-cards.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.classic-cards.update', $card->pin) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.card_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.pin') }}</label>
                    <input type="text" class="form-control" value="{{ $card->pin }}" disabled>
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.password') }}</label>
                    <input type="text" name="password" class="form-control @error('password') is-invalid @enderror" value="{{ old('password', $card->password) }}" maxlength="64">
                    @error('password')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.status') }}</label>
                    <select name="status" class="form-select @error('status') is-invalid @enderror">
                        <option value="active" {{ old('status', $card->status) == 'active' ? 'selected' : '' }}>{{ __('messages.active') }}</option>
                        <option value="revoked" {{ old('status', $card->status) == 'revoked' ? 'selected' : '' }}>{{ __('messages.revoked') }}</option>
                        <option value="expired" {{ old('status', $card->status) == 'expired' ? 'selected' : '' }}>{{ __('messages.expired') }}</option>
                        <option value="used" {{ old('status', $card->status) == 'used' ? 'selected' : '' }}>{{ __('messages.used') }}</option>
                    </select>
                    @error('status')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.gross_value') }}</label>
                    <input type="number" step="0.01" name="gross_value" class="form-control @error('gross_value') is-invalid @enderror" value="{{ old('gross_value', $card->gross_value) }}">
                    @error('gross_value')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.generated_on') }}</label>
                    <input type="datetime-local" name="generated_on" class="form-control @error('generated_on') is-invalid @enderror" value="{{ old('generated_on', $card->generated_on ? date('Y-m-d\TH:i', strtotime($card->generated_on)) : '') }}">
                    @error('generated_on')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.valid_till') }}</label>
                    <input type="date" name="valid_till" class="form-control @error('valid_till') is-invalid @enderror" value="{{ old('valid_till', $card->valid_till) }}">
                    @error('valid_till')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.service_name') }}</label>
                    <select name="servicename" class="form-select @error('servicename') is-invalid @enderror">
                        <option value="">{{ __('messages.none') }}</option>
                        @foreach($services as $srv)
                            <option value="{{ $srv }}" {{ old('servicename', $card->servicename) == $srv ? 'selected' : '' }}>{{ $srv }}</option>
                        @endforeach
                    </select>
                    @error('servicename')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.activated_by') }}</label>
                    <input type="text" name="activated_by" class="form-control @error('activated_by') is-invalid @enderror" value="{{ old('activated_by', $card->activated_by) }}" maxlength="32">
                    @error('activated_by')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.activated_on') }}</label>
                    <input type="datetime-local" name="activated_on" class="form-control @error('activated_on') is-invalid @enderror" value="{{ old('activated_on', $card->activated_on ? date('Y-m-d\TH:i', strtotime($card->activated_on)) : '') }}">
                    @error('activated_on')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.expiration') }}</label>
                    <input type="date" name="expiration" class="form-control @error('expiration') is-invalid @enderror" value="{{ old('expiration', $card->expiration) }}">
                    @error('expiration')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.available_time_minutes') }}</label>
                    <input type="number" name="available_time" class="form-control @error('available_time') is-invalid @enderror" value="{{ old('available_time', $card->available_time) }}">
                    @error('available_time')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.limits') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.dl_limit') }}</label>
                    <input type="number" name="dl_limit" class="form-control @error('dl_limit') is-invalid @enderror" value="{{ old('dl_limit', $card->dl_limit) }}">
                    @error('dl_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.ul_limit') }}</label>
                    <input type="number" name="ul_limit" class="form-control @error('ul_limit') is-invalid @enderror" value="{{ old('ul_limit', $card->ul_limit) }}">
                    @error('ul_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.total_limit') }}</label>
                    <input type="number" name="total_limit" class="form-control @error('total_limit') is-invalid @enderror" value="{{ old('total_limit', $card->total_limit) }}">
                    @error('total_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.online_time_limit') }}</label>
                    <input type="number" name="online_time_limit" class="form-control @error('online_time_limit') is-invalid @enderror" value="{{ old('online_time_limit', $card->online_time_limit) }}">
                    @error('online_time_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_card') }}</button>
        <a href="{{ route('admin.classic-cards.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
