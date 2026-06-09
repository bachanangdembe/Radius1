@extends('admin.layouts.app')
@section('title', __('messages.notification_settings'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.notification_settings') }}</h4>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.notification-settings') }}">
    @csrf
    <ul class="nav nav-tabs mb-3" id="settingsTabs" role="tablist">
        <li class="nav-item" role="presentation">
            <button class="nav-link active" id="email-tab" data-bs-toggle="tab" data-bs-target="#email" type="button" role="tab"><i class="bi bi-envelope"></i> {{ __('messages.email') }}</button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link" id="sms-tab" data-bs-toggle="tab" data-bs-target="#sms" type="button" role="tab"><i class="bi bi-chat-dots"></i> {{ __('messages.sms') }}</button>
        </li>
    </ul>
    <div class="tab-content" id="settingsTabsContent">
        <div class="tab-pane fade show active" id="email" role="tabpanel">
            <div class="card">
                <div class="card-header">{{ __('messages.email_configuration') }}</div>
                <div class="card-body">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">{{ __('messages.mailer') }}</label>
                            <input type="text" name="mail_mailer" class="form-control" value="{{ old('mail_mailer', $settings['mail_mailer'] ?? '') }}" placeholder="smtp">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">{{ __('messages.host') }}</label>
                            <input type="text" name="mail_host" class="form-control" value="{{ old('mail_host', $settings['mail_host'] ?? '') }}" placeholder="smtp.example.com">
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">{{ __('messages.port') }}</label>
                            <input type="text" name="mail_port" class="form-control" value="{{ old('mail_port', $settings['mail_port'] ?? '') }}" placeholder="587">
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">{{ __('messages.encryption') }}</label>
                            <input type="text" name="mail_encryption" class="form-control" value="{{ old('mail_encryption', $settings['mail_encryption'] ?? '') }}" placeholder="tls">
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">{{ __('messages.username') }}</label>
                            <input type="text" name="mail_username" class="form-control" value="{{ old('mail_username', $settings['mail_username'] ?? '') }}">
                        </div>
                        <div class="col-md-3">
                            <label class="form-label">{{ __('messages.password') }}</label>
                            <input type="password" name="mail_password" class="form-control" value="{{ old('mail_password', $settings['mail_password'] ?? '') }}">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">{{ __('messages.from_address') }}</label>
                            <input type="email" name="mail_from_address" class="form-control" value="{{ old('mail_from_address', $settings['mail_from_address'] ?? '') }}" placeholder="noreply@example.com">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">{{ __('messages.from_name') }}</label>
                            <input type="text" name="mail_from_name" class="form-control" value="{{ old('mail_from_name', $settings['mail_from_name'] ?? '') }}" placeholder="Radius Manager">
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="tab-pane fade" id="sms" role="tabpanel">
            <div class="card">
                <div class="card-header">{{ __('messages.sms_configuration') }}</div>
                <div class="card-body">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">{{ __('messages.api_url') }}</label>
                            <input type="text" name="sms_api_url" class="form-control" value="{{ old('sms_api_url', $settings['sms_api_url'] ?? '') }}" placeholder="https://api.sms-provider.com/send">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">{{ __('messages.api_key') }}</label>
                            <input type="password" name="sms_api_key" class="form-control" value="{{ old('sms_api_key', $settings['sms_api_key'] ?? '') }}">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">{{ __('messages.sender_id') }}</label>
                            <input type="text" name="sms_sender_id" class="form-control" value="{{ old('sms_sender_id', $settings['sms_sender_id'] ?? '') }}" placeholder="RADIUS">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">{{ __('messages.enabled') }}</label>
                            <select name="sms_enabled" class="form-select">
                                <option value="1" {{ (old('sms_enabled', $settings['sms_enabled'] ?? '') == '1') ? 'selected' : '' }}>{{ __('messages.yes') }}</option>
                                <option value="0" {{ (old('sms_enabled', $settings['sms_enabled'] ?? '') == '0') ? 'selected' : '' }}>{{ __('messages.no') }}</option>
                            </select>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="mt-3">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.save_settings') }}</button>
    </div>
</form>
@endsection
