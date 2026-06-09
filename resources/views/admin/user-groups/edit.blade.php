@extends('admin.layouts.app')
@section('title', __('messages.edit_user_group'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_user_group') }}: {{ $userGroup->groupname }}</h4>
    <a href="{{ route('admin.user-groups.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.user-groups.update', $userGroup->groupname) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.user_group_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.group_name') }}</label>
                    <input type="text" class="form-control" value="{{ $userGroup->groupname }}" disabled>
                    <input type="hidden" name="groupname" value="{{ $userGroup->groupname }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.description') }}</label>
                    <input type="text" name="description" class="form-control @error('description') is-invalid @enderror" value="{{ old('description', $userGroup->description) }}" maxlength="255">
                    @error('description')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_user_group') }}</button>
        <a href="{{ route('admin.user-groups.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
