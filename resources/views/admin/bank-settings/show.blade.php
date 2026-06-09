@extends('admin.layouts.app')
@section('title', __('messages.bank_setting') . ': ' . $bankSetting->bank_name)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.bank_setting') }}: {{ $bankSetting->bank_name }}</h4>
    <div class="d-flex gap-2">
        <a href="{{ route('admin.bank-settings.edit', $bankSetting->id) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.bank-settings.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card mb-4">
    <div class="card-body">
        <div class="row g-4">
            <div class="col-md-6">
                <table class="table table-borderless mb-0">
                    <tr>
                        <th class="text-muted" style="width: 40%">{{ __('messages.bank_name') }}</th>
                        <td><strong>{{ $bankSetting->bank_name }}</strong></td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.account_name') }}</th>
                        <td>{{ $bankSetting->account_name }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.account_number') }}</th>
                        <td><code>{{ $bankSetting->account_number }}</code></td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.branch') }}</th>
                        <td>{{ $bankSetting->branch ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.created_at') }}</th>
                        <td>{{ $bankSetting->created_at ? $bankSetting->created_at->format('Y-m-d H:i') : '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.updated_at') }}</th>
                        <td>{{ $bankSetting->updated_at ? $bankSetting->updated_at->format('Y-m-d H:i') : '-' }}</td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
