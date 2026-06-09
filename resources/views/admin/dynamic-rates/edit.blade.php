@extends('admin.layouts.app')
@section('title', 'Edit Dynamic Rate')
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">Edit Dynamic Rate #{{ $dynamicRate->id }}</h4>
    <a href="{{ route('admin.dynamic-rates.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> Back</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.dynamic-rates.update', $dynamicRate->id) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">Schedule</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">Day of Week</label>
                    <select name="day_of_week" class="form-select @error('day_of_week') is-invalid @enderror" required>
                        <option value="">-- Select Day --</option>
                        <option value="0" {{ old('day_of_week', $dynamicRate->day_of_week) == '0' ? 'selected' : '' }}>Sunday</option>
                        <option value="1" {{ old('day_of_week', $dynamicRate->day_of_week) == '1' ? 'selected' : '' }}>Monday</option>
                        <option value="2" {{ old('day_of_week', $dynamicRate->day_of_week) == '2' ? 'selected' : '' }}>Tuesday</option>
                        <option value="3" {{ old('day_of_week', $dynamicRate->day_of_week) == '3' ? 'selected' : '' }}>Wednesday</option>
                        <option value="4" {{ old('day_of_week', $dynamicRate->day_of_week) == '4' ? 'selected' : '' }}>Thursday</option>
                        <option value="5" {{ old('day_of_week', $dynamicRate->day_of_week) == '5' ? 'selected' : '' }}>Friday</option>
                        <option value="6" {{ old('day_of_week', $dynamicRate->day_of_week) == '6' ? 'selected' : '' }}>Saturday</option>
                    </select>
                    @error('day_of_week')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">Start Time</label>
                    <input type="time" name="start_time" class="form-control @error('start_time') is-invalid @enderror" value="{{ old('start_time', $dynamicRate->start_time) }}" required>
                    @error('start_time')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">End Time</label>
                    <input type="time" name="end_time" class="form-control @error('end_time') is-invalid @enderror" value="{{ old('end_time', $dynamicRate->end_time) }}" required>
                    @error('end_time')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Rate Limits</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">DL Rate (bps)</label>
                    <input type="number" name="dl_rate" class="form-control @error('dl_rate') is-invalid @enderror" value="{{ old('dl_rate', $dynamicRate->dl_rate) }}" required min="0">
                    @error('dl_rate')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">UL Rate (bps)</label>
                    <input type="number" name="ul_rate" class="form-control @error('ul_rate') is-invalid @enderror" value="{{ old('ul_rate', $dynamicRate->ul_rate) }}" required min="0">
                    @error('ul_rate')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">Priority</label>
                    <input type="number" name="priority" class="form-control @error('priority') is-invalid @enderror" value="{{ old('priority', $dynamicRate->priority) }}" min="0">
                    @error('priority')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Burst Parameters</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-3">
                    <label class="form-label">Burst DL</label>
                    <input type="number" name="burst_dl" class="form-control @error('burst_dl') is-invalid @enderror" value="{{ old('burst_dl', $dynamicRate->burst_dl) }}" min="0">
                    @error('burst_dl')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">Burst UL</label>
                    <input type="number" name="burst_ul" class="form-control @error('burst_ul') is-invalid @enderror" value="{{ old('burst_ul', $dynamicRate->burst_ul) }}" min="0">
                    @error('burst_ul')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">Burst Threshold DL</label>
                    <input type="number" name="burst_threshold_dl" class="form-control @error('burst_threshold_dl') is-invalid @enderror" value="{{ old('burst_threshold_dl', $dynamicRate->burst_threshold_dl) }}" min="0">
                    @error('burst_threshold_dl')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">Burst Threshold UL</label>
                    <input type="number" name="burst_threshold_ul" class="form-control @error('burst_threshold_ul') is-invalid @enderror" value="{{ old('burst_threshold_ul', $dynamicRate->burst_threshold_ul) }}" min="0">
                    @error('burst_threshold_ul')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">Burst Time DL</label>
                    <input type="number" name="burst_time_dl" class="form-control @error('burst_time_dl') is-invalid @enderror" value="{{ old('burst_time_dl', $dynamicRate->burst_time_dl) }}" min="0">
                    @error('burst_time_dl')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">Burst Time UL</label>
                    <input type="number" name="burst_time_ul" class="form-control @error('burst_time_ul') is-invalid @enderror" value="{{ old('burst_time_ul', $dynamicRate->burst_time_ul) }}" min="0">
                    @error('burst_time_ul')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>

    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> Update Dynamic Rate</button>
        <a href="{{ route('admin.dynamic-rates.index') }}" class="btn btn-outline-secondary">Cancel</a>
    </div>
</form>
@endsection
