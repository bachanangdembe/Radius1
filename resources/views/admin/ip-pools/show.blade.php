@extends('admin.layouts.app')
@section('title', __('messages.ip_pool') . ': ' . $ipPool->poolname)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.ip_pool') }}: {{ $ipPool->poolname }}</h4>
    <div>
        <a href="{{ route('admin.ip-pools.edit', $ipPool->poolname) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.ip-pools.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card">
    <div class="card-header">{{ __('messages.details') }}</div>
    <div class="card-body">
        <table class="table table-bordered">
            <tr>
                <th style="width:200px">{{ __('messages.pool_name') }}</th>
                <td>{{ $ipPool->poolname }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.first_ip') }}</th>
                <td>{{ $ipPool->first_ip ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.last_ip') }}</th>
                <td>{{ $ipPool->last_ip ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.next_pool') }}</th>
                <td>{{ $ipPool->next_pool ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.type') }}</th>
                <td><span class="badge badge-info">{{ $ipPool->type ?? 'N/A' }}</span></td>
            </tr>
            <tr>
                <th>{{ __('messages.description') }}</th>
                <td>{{ $ipPool->description ?? '-' }}</td>
            </tr>
        </table>
    </div>
</div>
@endsection
