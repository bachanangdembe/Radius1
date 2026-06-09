@extends('admin.layouts.app')
@section('title', __('messages.payment_gateways'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.payment_gateways') }}</h4>
</div>

<form method="POST" action="{{ route('admin.payment-gateways') }}">
    @csrf

    <ul class="nav nav-tabs mb-3" id="gatewayTabs" role="tablist">
        @foreach($gateways as $key => $gateway)
            <li class="nav-item" role="presentation">
                <button class="nav-link {{ $loop->first ? 'active' : '' }}" id="{{ $key }}-tab" data-bs-toggle="tab" data-bs-target="#{{ $key }}" type="button" role="tab">
                    <i class="{{ $gateway['icon'] }} me-1"></i> {{ $gateway['label'] }}
                </button>
            </li>
        @endforeach
    </ul>

    <div class="tab-content" id="gatewayTabsContent">
        @foreach($gateways as $key => $gateway)
            <div class="tab-pane fade {{ $loop->first ? 'show active' : '' }}" id="{{ $key }}" role="tabpanel">
                <div class="card">
                    <div class="card-header">
                        <i class="{{ $gateway['icon'] }} me-1"></i> {{ $gateway['label'] }} {{ __('messages.configuration') }}
                    </div>
                    <div class="card-body">
                        @foreach($gateway['fields'] as $fieldKey => $field)
                            @php
                                $currentValue = $settings->has($fieldKey) ? $settings[$fieldKey]->value : '';
                            @endphp

                            @if($field['type'] === 'toggle')
                                <div class="mb-3">
                                    <div class="form-check form-switch">
                                        <input type="hidden" name="{{ $fieldKey }}" value="0">
                                        <input class="form-check-input" type="checkbox" role="switch" id="{{ $fieldKey }}" name="{{ $fieldKey }}" value="1" {{ old($fieldKey, $currentValue) == '1' ? 'checked' : '' }}>
                                        <label class="form-check-label" for="{{ $fieldKey }}">{{ $field['label'] }}</label>
                                    </div>
                                </div>
                            @elseif($field['type'] === 'select')
                                <div class="mb-3">
                                    <label for="{{ $fieldKey }}" class="form-label">{{ $field['label'] }}</label>
                                    <select class="form-select" id="{{ $fieldKey }}" name="{{ $fieldKey }}">
                                        @foreach($field['options'] as $optValue => $optLabel)
                                            <option value="{{ $optValue }}" {{ old($fieldKey, $currentValue) == $optValue ? 'selected' : '' }}>{{ $optLabel }}</option>
                                        @endforeach
                                    </select>
                                </div>
                            @else
                                <div class="mb-3">
                                    <label for="{{ $fieldKey }}" class="form-label">{{ $field['label'] }}</label>
                                    <input type="{{ $field['type'] }}" class="form-control" id="{{ $fieldKey }}" name="{{ $fieldKey }}" value="{{ $field['type'] !== 'password' ? old($fieldKey, $currentValue) : '' }}" placeholder="{{ $field['type'] === 'password' ? __('messages.enter') . $field['label'] : '' }}">
                                </div>
                            @endif
                        @endforeach
                    </div>
                </div>
            </div>
        @endforeach
    </div>

    <div class="mt-3">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.save_settings') }}</button>
    </div>
</form>
@endsection
