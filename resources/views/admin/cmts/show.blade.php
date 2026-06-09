@extends('admin.layouts.app')
@section('title', __('messages.cmts') . ': ' . $cmts->cmtsname)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.cmts') }}: {{ $cmts->cmtsname }}</h4>
    <div>
        <a href="{{ route('admin.cmts.edit', $cmts->cmtsname) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.cmts.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card">
    <div class="card-header">{{ __('messages.details') }}</div>
    <div class="card-body">
        <table class="table table-bordered">
            <tr>
                <th style="width:200px">{{ __('messages.cmts_name') }}</th>
                <td>{{ $cmts->cmtsname }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.ip_address') }}</th>
                <td>{{ $cmts->cmtsipaddress ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.snmp_community') }}</th>
                <td>{{ $cmts->snmp_community ?? '-' }}</td>
            </tr>
            <tr>
                <th>{{ __('messages.description') }}</th>
                <td>{{ $cmts->description ?? '-' }}</td>
            </tr>
        </table>
    </div>
</div>
@endsection
