@extends('admin.layouts.app')
@section('title', __('messages.user_group') . ': ' . $userGroup->groupname)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.user_group') }}: {{ $userGroup->groupname }}</h4>
    <div>
        <a href="{{ route('admin.user-groups.edit', $userGroup->groupname) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.user-groups.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card">
    <div class="card-header">{{ __('messages.details') }}</div>
    <div class="card-body">
        <table class="table table-bordered">
            <tr>
                <th style="width:200px">{{ __('messages.group_name') }}</th>
                <td>{{ $userGroup->groupname }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.description') }}</th>
                <td>{{ $userGroup->description ?? '-' }}</td>
            </tr>
        </table>
    </div>
</div>
@endsection
