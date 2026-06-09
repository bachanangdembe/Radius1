@extends('admin.layouts.app')
@section('title', __('messages.edit_ip_pool'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_ip_pool') }}: {{ $ipPool->poolname }}</h4>
    <a href="{{ route('admin.ip-pools.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.ip-pools.update', $ipPool->poolname) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.ip_pool_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.pool_name') }}</label>
                    <input type="text" class="form-control" value="{{ $ipPool->poolname }}" disabled>
                    <input type="hidden" name="poolname" value="{{ $ipPool->poolname }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.first_ip') }}</label>
                    <input type="text" name="first_ip" class="form-control @error('first_ip') is-invalid @enderror" value="{{ old('first_ip', $ipPool->first_ip) }}" placeholder="0.0.0.0">
                    @error('first_ip')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.last_ip') }}</label>
                    <input type="text" name="last_ip" class="form-control @error('last_ip') is-invalid @enderror" value="{{ old('last_ip', $ipPool->last_ip) }}" placeholder="0.0.0.0">
                    @error('last_ip')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.next_pool') }}</label>
                    <input type="text" name="next_pool" class="form-control" value="{{ old('next_pool', $ipPool->next_pool) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.type') }}</label>
                    <select name="type" class="form-select @error('type') is-invalid @enderror">
                        <option value="">{{ __('messages.select_option') }}</option>
                        <option value="DOCSIS" {{ old('type', $ipPool->type) == 'DOCSIS' ? 'selected' : '' }}>DOCSIS</option>
                        <option value="RADIUS" {{ old('type', $ipPool->type) == 'RADIUS' ? 'selected' : '' }}>RADIUS</option>
                    </select>
                    @error('type')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-12">
                    <label class="form-label">{{ __('messages.description') }}</label>
                    <textarea name="description" class="form-control @error('description') is-invalid @enderror" rows="2">{{ old('description', $ipPool->description) }}</textarea>
                    @error('description')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_ip_pool') }}</button>
        <a href="{{ route('admin.ip-pools.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
