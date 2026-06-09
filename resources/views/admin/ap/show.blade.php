@extends('admin.layouts.app')
@section('title', __('messages.access_point') . ': ' . $accessPoint->apname)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.access_point') }}: {{ $accessPoint->apname }}</h4>
    <div>
        <a href="{{ route('admin.ap.edit', $accessPoint->apname) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.ap.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card">
    <div class="card-header">{{ __('messages.details') }}</div>
    <div class="card-body">
        <table class="table table-bordered">
            <tr>
                <th style="width:200px">{{ __('messages.ap_name') }}</th>
                <td>{{ $accessPoint->apname }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.ip_address') }}</th>
                <td>{{ $accessPoint->apipaddress ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.access_mode') }}</th>
                <td><span class="badge badge-info">{{ $accessPoint->accessmode ?? __('messages.n_a') }}</span></td>
            </tr>
            <tr>
                <th>{{ __('messages.snmp_community') }}</th>
                <td>{{ $accessPoint->snmp_community ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.api_username') }}</th>
                <td>{{ $accessPoint->apiusername ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.api_password') }}</th>
                <td>{{ $accessPoint->apipassword ? str_repeat('*', strlen($accessPoint->apipassword)) : '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.description') }}</th>
                <td>{{ $accessPoint->description ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.status') }}</th>
                <td>
                    @if($accessPoint->enable)
                        <span class="badge badge-success">{{ __('messages.enabled') }}</span>
                    @else
                        <span class="badge badge-danger">{{ __('messages.disabled') }}</span>
                    @endif
                </td>
            </tr>
        </table>
    </div>
</div>
@endsection
