@extends('admin.layouts.app')
@section('title', __('messages.edit_special_accounting'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_special_accounting_rule') }}</h4>
    <a href="{{ route('admin.special-accounting.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.special-accounting.update', $record->id) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.rule_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.day_of_week') }}</label>
                    <select name="day_of_week" class="form-select @error('day_of_week') is-invalid @enderror">
                        <option value="">{{ __('messages.select_day') }}</option>
                        @foreach(\App\Models\SpecialAccounting::$days as $i => $day)
                            <option value="{{ $i }}" {{ old('day_of_week', $record->day_of_week) == $i ? 'selected' : '' }}>{{ $day }}</option>
                        @endforeach
                    </select>
                    @error('day_of_week')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.start_time') }}</label>
                    <input type="time" name="start_time" class="form-control @error('start_time') is-invalid @enderror" value="{{ old('start_time', $record->start_time) }}">
                    @error('start_time')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.end_time') }}</label>
                    <input type="time" name="end_time" class="form-control @error('end_time') is-invalid @enderror" value="{{ old('end_time', $record->end_time) }}">
                    @error('end_time')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.time_ratio') }}</label>
                    <input type="number" step="0.01" min="0" max="999.99" name="time_ratio" class="form-control @error('time_ratio') is-invalid @enderror" value="{{ old('time_ratio', $record->time_ratio) }}">
                    @error('time_ratio')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.dl_ratio') }}</label>
                    <input type="number" step="0.01" min="0" max="999.99" name="dl_ratio" class="form-control @error('dl_ratio') is-invalid @enderror" value="{{ old('dl_ratio', $record->dl_ratio) }}">
                    @error('dl_ratio')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.ul_ratio') }}</label>
                    <input type="number" step="0.01" min="0" max="999.99" name="ul_ratio" class="form-control @error('ul_ratio') is-invalid @enderror" value="{{ old('ul_ratio', $record->ul_ratio) }}">
                    @error('ul_ratio')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.connection_allowed') }}</label>
                    <select name="connection_allowed" class="form-select @error('connection_allowed') is-invalid @enderror">
                        <option value="yes" {{ old('connection_allowed', $record->connection_allowed) == 'yes' ? 'selected' : '' }}>{{ __('messages.yes') }}</option>
                        <option value="no" {{ old('connection_allowed', $record->connection_allowed) == 'no' ? 'selected' : '' }}>{{ __('messages.no') }}</option>
                    </select>
                    @error('connection_allowed')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_rule') }}</button>
        <a href="{{ route('admin.special-accounting.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
