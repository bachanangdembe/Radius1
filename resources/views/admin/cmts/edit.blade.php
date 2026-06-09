@extends('admin.layouts.app')
@section('title', __('messages.edit_cmts'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_cmts') }}: {{ $cmts->cmtsname }}</h4>
    <a href="{{ route('admin.cmts.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.cmts.update', $cmts->cmtsname) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.cmts_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.cmts_name') }}</label>
                    <input type="text" class="form-control" value="{{ $cmts->cmtsname }}" disabled>
                    <input type="hidden" name="cmtsname" value="{{ $cmts->cmtsname }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.ip_address') }}</label>
                    <input type="text" name="cmtsipaddress" class="form-control @error('cmtsipaddress') is-invalid @enderror" value="{{ old('cmtsipaddress', $cmts->cmtsipaddress) }}" placeholder="0.0.0.0">
                    @error('cmtsipaddress')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.snmp_community') }}</label>
                    <input type="text" name="snmp_community" class="form-control" value="{{ old('snmp_community', $cmts->snmp_community) }}">
                </div>
                <div class="col-md-12">
                    <label class="form-label">{{ __('messages.description') }}</label>
                    <textarea name="description" class="form-control @error('description') is-invalid @enderror" rows="2">{{ old('description', $cmts->description) }}</textarea>
                    @error('description')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_cmts') }}</button>
        <a href="{{ route('admin.cmts.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
