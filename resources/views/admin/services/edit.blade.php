@extends('admin.layouts.app')
@section('title', __('messages.edit_service'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_service') }}: {{ $service->srvname }}</h4>
    <a href="{{ route('admin.services.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.services.update', $service->srvname) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.basic') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.service_name') }}</label>
                    <input type="text" class="form-control" value="{{ $service->srvname }}" disabled>
                    <input type="hidden" name="srvname" value="{{ $service->srvname }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.type') }}</label>
                    <select name="srctype" class="form-select @error('srctype') is-invalid @enderror">
                        <option value="0" {{ old('srctype', $service->srctype) == '0' ? 'selected' : '' }}>{{ __('messages.prepaid') }}</option>
                        <option value="1" {{ old('srctype', $service->srctype) == '1' ? 'selected' : '' }}>{{ __('messages.postpaid') }}</option>
                        <option value="2" {{ old('srctype', $service->srctype) == '2' ? 'selected' : '' }}>{{ __('messages.prepaid_card') }}</option>
                    </select>
                    @error('srctype')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.description') }}</label>
                    <textarea name="description" class="form-control" rows="1">{{ old('description', $service->description) }}</textarea>
                </div>
                <div class="col-md-3 d-flex align-items-end">
                    <div class="form-check form-switch">
                        <input type="hidden" name="enable" value="0">
                        <input type="checkbox" name="enable" class="form-check-input" value="1" {{ old('enable', $service->enable) ? 'checked' : '' }} id="enable">
                        <label class="form-check-label" for="enable">{{ __('messages.enabled') }}</label>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.pricing_bandwidth') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.price_net') }}</label>
                    <input type="number" step="0.01" name="price_net" class="form-control" value="{{ old('price_net', $service->price_net) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.price_gross') }}</label>
                    <input type="number" step="0.01" name="price_gross" class="form-control" value="{{ old('price_gross', $service->price_gross) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.vat_percent') }}</label>
                    <input type="number" step="0.01" name="vat" class="form-control" value="{{ old('vat', $service->vat) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.dl_rate_kbps') }}</label>
                    <input type="number" name="dl_rate" class="form-control" value="{{ old('dl_rate', $service->dl_rate) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.ul_rate_kbps') }}</label>
                    <input type="number" name="ul_rate" class="form-control" value="{{ old('ul_rate', $service->ul_rate) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.dl_limit_mb') }}</label>
                    <input type="number" name="dl_limit" class="form-control" value="{{ old('dl_limit', $service->dl_limit) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.ul_limit_mb') }}</label>
                    <input type="number" name="ul_limit" class="form-control" value="{{ old('ul_limit', $service->ul_limit) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.total_limit_mb') }}</label>
                    <input type="number" name="total_limit" class="form-control" value="{{ old('total_limit', $service->total_limit) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.ip_pool') }}</label>
                    <select name="ippool" class="form-select @error('ippool') is-invalid @enderror">
                        <option value="">-- {{ __('messages.none') }} --</option>
                        @foreach($ippools as $pool)
                            <option value="{{ $pool->poolname }}" {{ old('ippool', $service->ippool) == $pool->poolname ? 'selected' : '' }}>{{ $pool->poolname }}</option>
                        @endforeach
                    </select>
                    @error('ippool')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.priority') }}</label>
                    <input type="number" name="priority" class="form-control" value="{{ old('priority', $service->priority ?? 0) }}">
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.limits_quotas') }}</div>
        <div class="card-body">
            <h6 class="text-muted mb-3">{{ __('messages.time_traffic') }}</h6>
            <div class="row g-3 mb-4">
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.expiration_limit_days') }}</label>
                    <input type="number" name="expiration_limit" class="form-control" value="{{ old('expiration_limit', $service->expiration_limit) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.online_time_limit_min') }}</label>
                    <input type="number" name="online_time_limit" class="form-control" value="{{ old('online_time_limit', $service->online_time_limit) }}">
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch mt-4">
                        <input type="hidden" name="add_mode_date" value="0">
                        <input type="checkbox" name="add_mode_date" class="form-check-input" value="1" {{ old('add_mode_date', $service->add_mode_date) ? 'checked' : '' }} id="add_mode_date">
                        <label class="form-check-label" for="add_mode_date">{{ __('messages.add_mode_date') }}</label>
                    </div>
                    <input type="text" name="date_unit" class="form-control mt-2" placeholder="{{ __('messages.date_unit') }}" value="{{ old('date_unit', $service->date_unit) }}">
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch mt-4">
                        <input type="hidden" name="add_mode_traffic" value="0">
                        <input type="checkbox" name="add_mode_traffic" class="form-check-input" value="1" {{ old('add_mode_traffic', $service->add_mode_traffic) ? 'checked' : '' }} id="add_mode_traffic">
                        <label class="form-check-label" for="add_mode_traffic">{{ __('messages.add_mode_traffic') }}</label>
                    </div>
                    <div class="row mt-2 g-1">
                        <div class="col-4"><input type="text" name="traffic_unit_dl" class="form-control form-control-sm" placeholder="{{ __('messages.dl_short') }}" value="{{ old('traffic_unit_dl', $service->traffic_unit_dl) }}"></div>
                        <div class="col-4"><input type="text" name="traffic_unit_ul" class="form-control form-control-sm" placeholder="{{ __('messages.ul_short') }}" value="{{ old('traffic_unit_ul', $service->traffic_unit_ul) }}"></div>
                        <div class="col-4"><input type="text" name="traffic_unit_total" class="form-control form-control-sm" placeholder="{{ __('messages.total') }}" value="{{ old('traffic_unit_total', $service->traffic_unit_total) }}"></div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch mt-4">
                        <input type="hidden" name="add_mode_time" value="0">
                        <input type="checkbox" name="add_mode_time" class="form-check-input" value="1" {{ old('add_mode_time', $service->add_mode_time) ? 'checked' : '' }} id="add_mode_time">
                        <label class="form-check-label" for="add_mode_time">{{ __('messages.add_mode_time') }}</label>
                    </div>
                    <input type="text" name="time_unit" class="form-control mt-2" placeholder="{{ __('messages.time_unit') }}" value="{{ old('time_unit', $service->time_unit) }}">
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch mt-4">
                        <input type="hidden" name="reset_ctr" value="0">
                        <input type="checkbox" name="reset_ctr" class="form-check-input" value="1" {{ old('reset_ctr', $service->reset_ctr) ? 'checked' : '' }} id="reset_ctr">
                        <label class="form-check-label" for="reset_ctr">{{ __('messages.reset_counter') }}</label>
                    </div>
                </div>
            </div>
            <hr>
            <h6 class="text-muted mb-3">{{ __('messages.daily_quotas') }}</h6>
            <div class="row g-3 mb-4">
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.daily_dl_quota') }}</label>
                    <input type="number" name="daily_dl_quota" class="form-control" value="{{ old('daily_dl_quota', $service->daily_dl_quota) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.daily_ul_quota') }}</label>
                    <input type="number" name="daily_ul_quota" class="form-control" value="{{ old('daily_ul_quota', $service->daily_ul_quota) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.daily_total_quota') }}</label>
                    <input type="number" name="daily_total_quota" class="form-control" value="{{ old('daily_total_quota', $service->daily_total_quota) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.daily_time_quota_min') }}</label>
                    <input type="number" name="daily_time_quota" class="form-control" value="{{ old('daily_time_quota', $service->daily_time_quota) }}">
                </div>
            </div>
            <hr>
            <h6 class="text-muted mb-3">{{ __('messages.burst') }}</h6>
            <div class="row g-3">
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.burst_dl') }}</label>
                    <input type="number" name="burst_dl" class="form-control" value="{{ old('burst_dl', $service->burst_dl) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.burst_ul') }}</label>
                    <input type="number" name="burst_ul" class="form-control" value="{{ old('burst_ul', $service->burst_ul) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.threshold_dl') }}</label>
                    <input type="number" name="burst_threshold_dl" class="form-control" value="{{ old('burst_threshold_dl', $service->burst_threshold_dl) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.threshold_ul') }}</label>
                    <input type="number" name="burst_threshold_ul" class="form-control" value="{{ old('burst_threshold_ul', $service->burst_threshold_ul) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.burst_time_dl') }}</label>
                    <input type="number" name="burst_time_dl" class="form-control" value="{{ old('burst_time_dl', $service->burst_time_dl) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.burst_time_ul') }}</label>
                    <input type="number" name="burst_time_ul" class="form-control" value="{{ old('burst_time_ul', $service->burst_time_ul) }}">
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.advanced') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.next_expired_service') }}</label>
                    <input type="text" name="next_expired_service" class="form-control" value="{{ old('next_expired_service', $service->next_expired_service) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.next_disabled_service') }}</label>
                    <input type="text" name="next_disabled_service" class="form-control" value="{{ old('next_disabled_service', $service->next_disabled_service) }}">
                </div>
                @php
                    $selectedNases = old('allowed_nasses', $service->allowed_nasses ? explode(',', $service->allowed_nasses) : []);
                    $selectedManagers = old('available_for_managers', $service->available_for_managers ? explode(',', $service->available_for_managers) : []);
                @endphp
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.allowed_nas_devices') }}</label>
                    <select name="allowed_nasses[]" class="form-select form-select-sm" multiple size="3">
                        @foreach($nases as $nas)
                            <option value="{{ $nas->nasname }}" {{ in_array($nas->nasname, $selectedNases) ? 'selected' : '' }}>{{ $nas->nasname }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.available_for_managers') }}</label>
                    <select name="available_for_managers[]" class="form-select form-select-sm" multiple size="3">
                        @foreach($managers as $m)
                            <option value="{{ $m->managername }}" {{ in_array($m->managername, $selectedManagers) ? 'selected' : '' }}>{{ $m->managername }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-12">
                    <label class="form-label">{{ __('messages.custom_radius_attributes') }}</label>
                    <textarea name="custom_radius_attrs" class="form-control" rows="3">{{ old('custom_radius_attrs', $service->custom_radius_attrs) }}</textarea>
                </div>
                <div class="col-md-2">
                    <div class="form-check form-switch">
                        <input type="hidden" name="ignore_static_ip" value="0">
                        <input type="checkbox" name="ignore_static_ip" class="form-check-input" value="1" {{ old('ignore_static_ip', $service->ignore_static_ip) ? 'checked' : '' }} id="ignore_static_ip">
                        <label class="form-check-label" for="ignore_static_ip">{{ __('messages.ignore_static_ip') }}</label>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="form-check form-switch">
                        <input type="hidden" name="generate_tftp_boot" value="0">
                        <input type="checkbox" name="generate_tftp_boot" class="form-check-input" value="1" {{ old('generate_tftp_boot', $service->generate_tftp_boot) ? 'checked' : '' }} id="generate_tftp_boot">
                        <label class="form-check-label" for="generate_tftp_boot">{{ __('messages.generate_tftp_boot') }}</label>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="form-check form-switch">
                        <input type="hidden" name="advanced_cm_config" value="0">
                        <input type="checkbox" name="advanced_cm_config" class="form-check-input" value="1" {{ old('advanced_cm_config', $service->advanced_cm_config) ? 'checked' : '' }} id="advanced_cm_config">
                        <label class="form-check-label" for="advanced_cm_config">{{ __('messages.advanced_cm_config') }}</label>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="form-check form-switch">
                        <input type="hidden" name="available_ucp" value="0">
                        <input type="checkbox" name="available_ucp" class="form-check-input" value="1" {{ old('available_ucp', $service->available_ucp) ? 'checked' : '' }} id="available_ucp">
                        <label class="form-check-label" for="available_ucp">{{ __('messages.available_ucp') }}</label>
                    </div>
                </div>
                <div class="col-md-2">
                    <div class="form-check form-switch">
                        <input type="hidden" name="auto_renew" value="0">
                        <input type="checkbox" name="auto_renew" class="form-check-input" value="1" {{ old('auto_renew', $service->auto_renew) ? 'checked' : '' }} id="auto_renew">
                        <label class="form-check-label" for="auto_renew">{{ __('messages.auto_renew') }}</label>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_service') }}</button>
        <a href="{{ route('admin.services.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@endsection
