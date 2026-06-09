@extends('admin.layouts.app')
@section('title', 'Edit IAS Template')
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">Edit IAS Template: {{ $template->iasname }}</h4>
    <a href="{{ route('admin.ias.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> Back</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.ias.update', $template->iasname) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">Template Details</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">IAS Name</label>
                    <input type="text" class="form-control" value="{{ $template->iasname }}" disabled>
                    <input type="hidden" name="iasname" value="{{ $template->iasname }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">Price</label>
                    <input type="number" step="0.01" name="price" class="form-control @error('price') is-invalid @enderror" value="{{ old('price', $template->price) }}" required>
                    @error('price')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">Service Name</label>
                    <input type="text" name="servicename" class="form-control @error('servicename') is-invalid @enderror" value="{{ old('servicename', $template->servicename) }}" maxlength="32">
                    @error('servicename')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">Expiration Date</label>
                    <input type="date" name="expiration_date" class="form-control @error('expiration_date') is-invalid @enderror" value="{{ old('expiration_date', $template->expiration_date) }}">
                    @error('expiration_date')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">Expiration Type</label>
                    <input type="text" name="expiration_type" class="form-control @error('expiration_type') is-invalid @enderror" value="{{ old('expiration_type', $template->expiration_type) }}" maxlength="32">
                    @error('expiration_type')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">Available Time</label>
                    <input type="number" name="available_time" class="form-control @error('available_time') is-invalid @enderror" value="{{ old('available_time', $template->available_time) }}">
                    @error('available_time')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">DL Limit</label>
                    <input type="number" name="dl_limit" class="form-control @error('dl_limit') is-invalid @enderror" value="{{ old('dl_limit', $template->dl_limit) }}">
                    @error('dl_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">UL Limit</label>
                    <input type="number" name="ul_limit" class="form-control @error('ul_limit') is-invalid @enderror" value="{{ old('ul_limit', $template->ul_limit) }}">
                    @error('ul_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">Total Limit</label>
                    <input type="number" name="total_limit" class="form-control @error('total_limit') is-invalid @enderror" value="{{ old('total_limit', $template->total_limit) }}">
                    @error('total_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">Online Time Limit</label>
                    <input type="number" name="online_time_limit" class="form-control @error('online_time_limit') is-invalid @enderror" value="{{ old('online_time_limit', $template->online_time_limit) }}">
                    @error('online_time_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">Simuse</label>
                    <input type="number" name="simuse" class="form-control @error('simuse') is-invalid @enderror" value="{{ old('simuse', $template->simuse) }}" min="1">
                    @error('simuse')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <div class="form-check form-switch">
                        <input type="hidden" name="enable" value="0">
                        <input type="checkbox" name="enable" class="form-check-input" value="1" {{ old('enable', $template->enable) ? 'checked' : '' }} id="enable">
                        <label class="form-check-label" for="enable">Enable</label>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> Update Template</button>
        <a href="{{ route('admin.ias.index') }}" class="btn btn-outline-secondary">Cancel</a>
    </div>
</form>
@endsection
