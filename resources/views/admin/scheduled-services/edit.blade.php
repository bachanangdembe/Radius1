@extends('admin.layouts.app')
@section('title', __('messages.edit_scheduled_service'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_scheduled_service') }} #{{ $scheduledService->id }}</h4>
    <a href="{{ route('admin.scheduled-services.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.scheduled-services.update', $scheduledService->id) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.schedule_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.username') }}</label>
                    <input type="text" name="username" class="form-control @error('username') is-invalid @enderror" value="{{ old('username', $scheduledService->username) }}" required maxlength="32">
                    @error('username')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.old_service') }}</label>
                    <select name="old_service" class="form-select @error('old_service') is-invalid @enderror" required>
                        <option value="">{{ __('messages.select_option') }}</option>
                        @foreach($services as $svc)
                            <option value="{{ $svc->srvname }}" {{ old('old_service', $scheduledService->old_service) == $svc->srvname ? 'selected' : '' }}>{{ $svc->srvname }}</option>
                        @endforeach
                    </select>
                    @error('old_service')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.new_service') }}</label>
                    <select name="new_service" class="form-select @error('new_service') is-invalid @enderror" required>
                        <option value="">{{ __('messages.select_option') }}</option>
                        @foreach($services as $svc)
                            <option value="{{ $svc->srvname }}" {{ old('new_service', $scheduledService->new_service) == $svc->srvname ? 'selected' : '' }}>{{ $svc->srvname }}</option>
                        @endforeach
                    </select>
                    @error('new_service')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.requested_on') }}</label>
                    <input type="datetime-local" name="requested_on" class="form-control @error('requested_on') is-invalid @enderror" value="{{ old('requested_on', $scheduledService->requested_on ? $scheduledService->requested_on->format('Y-m-d\TH:i') : '') }}" required>
                    @error('requested_on')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.requested_by') }}</label>
                    <input type="text" name="requested_by" class="form-control @error('requested_by') is-invalid @enderror" value="{{ old('requested_by', $scheduledService->requested_by) }}" required maxlength="32">
                    @error('requested_by')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.scheduled_to') }}</label>
                    <input type="datetime-local" name="scheduled_to" class="form-control @error('scheduled_to') is-invalid @enderror" value="{{ old('scheduled_to', $scheduledService->scheduled_to ? $scheduledService->scheduled_to->format('Y-m-d\TH:i') : '') }}" required>
                    @error('scheduled_to')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.status') }}</label>
                    <select name="status" class="form-select @error('status') is-invalid @enderror">
                        <option value="pending" {{ old('status', $scheduledService->status) == 'pending' ? 'selected' : '' }}>{{ __('messages.pending') }}</option>
                        <option value="approved" {{ old('status', $scheduledService->status) == 'approved' ? 'selected' : '' }}>{{ __('messages.approved') }}</option>
                        <option value="executed" {{ old('status', $scheduledService->status) == 'executed' ? 'selected' : '' }}>{{ __('messages.executed') }}</option>
                        <option value="cancelled" {{ old('status', $scheduledService->status) == 'cancelled' ? 'selected' : '' }}>{{ __('messages.cancelled') }}</option>
                    </select>
                    @error('status')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_schedule') }}</button>
        <a href="{{ route('admin.scheduled-services.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
