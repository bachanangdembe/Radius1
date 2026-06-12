@extends('admin.layouts.app')
@section('title', 'Create User')
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.create_user') }}</h4>
    <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.users.store') }}">
    @csrf
    <div class="card mb-3">
        <div class="card-header py-2">{{ __('messages.account_personal') }}</div>
        <div class="card-body py-2">
            <div class="row g-2">
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.username') }}</label>
                    <input type="text" name="username" class="form-control form-control-sm @error('username') is-invalid @enderror" value="{{ old('username') }}" required maxlength="32">
                    @error('username')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label small mb-0">{{ __('messages.password') }}</label>
                    <input type="password" name="password" class="form-control form-control-sm @error('password') is-invalid @enderror" required>
                    @error('password')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label small mb-0">{{ __('messages.confirm_password') }}</label>
                    <input type="password" name="password_confirmation" class="form-control form-control-sm" required>
                </div>
                <div class="col-md-2">
                    <label class="form-label small mb-0">{{ __('messages.account_type') }}</label>
                    <select name="acctype" class="form-select form-select-sm @error('acctype') is-invalid @enderror">
                        <option value="0" {{ old('acctype') == '0' ? 'selected' : '' }}>{{ __('messages.regular') }}</option>
                        <option value="1" {{ old('acctype') == '1' ? 'selected' : '' }}>{{ __('messages.mac_only') }}</option>
                        <option value="2" {{ old('acctype') == '2' ? 'selected' : '' }}>{{ __('messages.card') }}</option>
                        <option value="3" {{ old('acctype') == '3' ? 'selected' : '' }}>{{ __('messages.mt_acl') }}</option>
                        <option value="4" {{ old('acctype') == '4' ? 'selected' : '' }}>{{ __('messages.classic_prepaid') }}</option>
                        <option value="5" {{ old('acctype') == '5' ? 'selected' : '' }}>{{ __('messages.staros_acl') }}</option>
                        <option value="6" {{ old('acctype') == '6' ? 'selected' : '' }}>{{ __('messages.ias') }}</option>
                        <option value="7" {{ old('acctype') == '7' ? 'selected' : '' }}>{{ __('messages.docsis') }}</option>
                        <option value="8" {{ old('acctype') == '8' ? 'selected' : '' }}>{{ __('messages.dhcp') }}</option>
                    </select>
                    @error('acctype')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label small mb-0">{{ __('messages.first_name') }}</label>
                    <input type="text" name="firstname" class="form-control form-control-sm @error('firstname') is-invalid @enderror" value="{{ old('firstname') }}">
                    @error('firstname')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.last_name') }}</label>
                    <input type="text" name="lastname" class="form-control form-control-sm @error('lastname') is-invalid @enderror" value="{{ old('lastname') }}">
                    @error('lastname')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.company') }}</label>
                    <input type="text" name="company" class="form-control form-control-sm @error('company') is-invalid @enderror" value="{{ old('company') }}">
                    @error('company')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.email') }}</label>
                    <input type="email" name="email" class="form-control form-control-sm @error('email') is-invalid @enderror" value="{{ old('email') }}">
                    @error('email')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.mobile') }}</label>
                    <input type="text" name="mobile" class="form-control form-control-sm @error('mobile') is-invalid @enderror" value="{{ old('mobile') }}">
                    @error('mobile')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label small mb-0">{{ __('messages.address') }}</label>
                    <input type="text" name="address" class="form-control form-control-sm @error('address') is-invalid @enderror" value="{{ old('address') }}">
                    @error('address')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label small mb-0">{{ __('messages.city') }}</label>
                    <input type="text" name="city" class="form-control form-control-sm @error('city') is-invalid @enderror" value="{{ old('city') }}">
                    @error('city')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label small mb-0">{{ __('messages.state') }}</label>
                    <input type="text" name="state" class="form-control form-control-sm @error('state') is-invalid @enderror" value="{{ old('state') }}">
                    @error('state')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label small mb-0">{{ __('messages.country') }}</label>
                    <input type="text" name="country" class="form-control form-control-sm @error('country') is-invalid @enderror" value="{{ old('country') }}">
                    @error('country')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>

            </div>
        </div>
    </div>
    <div class="card mb-3">
        <div class="card-header py-2">{{ __('messages.service_limits') }}</div>
        <div class="card-body py-2">
            <div class="row g-2">
                <div class="col-md-4">
                    <label class="form-label small mb-0">{{ __('messages.service') }}</label>
                    <select name="service" class="form-select form-select-sm @error('service') is-invalid @enderror">
                        @foreach($services ?? [] as $srv)
                            <option value="{{ $srv->srvname }}" {{ old('service') == $srv->srvname ? 'selected' : '' }}>{{ $srv->srvname }}</option>
                        @endforeach
                    </select>
                    @error('service')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label small mb-0">{{ __('messages.group') }}</label>
                    <select name="groupname" class="form-select form-select-sm @error('groupname') is-invalid @enderror">
                        @foreach($groups ?? [] as $g)
                            <option value="{{ $g->groupname }}" {{ old('groupname') == $g->groupname ? 'selected' : '' }}>{{ $g->groupname }}</option>
                        @endforeach
                    </select>
                    @error('groupname')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label small mb-0">{{ __('messages.owner') }}</label>
                    @php $isSuper = auth('manager')->user()->username === 'admin' || auth('manager')->user()->access_all_users; @endphp
                    @if($isSuper)
                    <select name="owner" class="form-select form-select-sm @error('owner') is-invalid @enderror">
                        @foreach($managers ?? [] as $mgr)
                            <option value="{{ $mgr->managername }}" {{ old('owner', auth('manager')->user()->managername) == $mgr->managername ? 'selected' : '' }}>{{ $mgr->managername }}</option>
                        @endforeach
                    </select>
                    @else
                    <input type="text" class="form-control form-control-sm" value="{{ auth('manager')->user()->managername }}" disabled>
                    <input type="hidden" name="owner" value="{{ auth('manager')->user()->managername }}">
                    @endif
                    @error('owner')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                @if(auth('manager')->user()->list_services)
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.expiration') }}</label>
                    <input type="date" name="expiration" class="form-control form-control-sm @error('expiration') is-invalid @enderror" value="{{ old('expiration') }}">
                    @error('expiration')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.deposit') }}</label>
                    <input type="number" step="0.01" name="deposit" class="form-control form-control-sm @error('deposit') is-invalid @enderror" value="{{ old('deposit', '0') }}">
                    @error('deposit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.static_ip') }}</label>
                    <input type="text" name="static_ip" class="form-control form-control-sm @error('static_ip') is-invalid @enderror" value="{{ old('static_ip') }}" placeholder="0.0.0.0">
                    @error('static_ip')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                @endif
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.mac_address') }} <span id="mac-hint" class="text-danger fw-bold" style="display:none">*</span></label>
                    <input type="text" name="mac" class="form-control form-control-sm @error('mac') is-invalid @enderror" value="{{ old('mac') }}" placeholder="xx:xx:xx:xx:xx:xx">
                    @error('mac')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.online_time') }}</label>
                    <input type="number" name="online_time_limit" class="form-control form-control-sm @error('online_time_limit') is-invalid @enderror" value="{{ old('online_time_limit') }}">
                    @error('online_time_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.simultaneous_use') }}</label>
                    <input type="number" name="simuse" class="form-control form-control-sm @error('simuse') is-invalid @enderror" value="{{ old('simuse', '1') }}" min="0">
                    @error('simuse')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.dl_rate') }}</label>
                    <input type="number" name="dl_rate" class="form-control form-control-sm @error('dl_rate') is-invalid @enderror" value="{{ old('dl_rate') }}">
                    @error('dl_rate')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label small mb-0">{{ __('messages.ul_rate') }}</label>
                    <input type="number" name="ul_rate" class="form-control form-control-sm @error('ul_rate') is-invalid @enderror" value="{{ old('ul_rate') }}">
                    @error('ul_rate')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-3">
        <div class="card-header py-2">{{ __('messages.alerts') }}</div>
        <div class="card-body py-2">
            <div class="d-flex gap-3">
                <div class="form-check form-switch">
                    <input type="hidden" name="enableuser" value="0">
                    <input type="checkbox" name="enableuser" class="form-check-input" value="1" {{ old('enableuser', '1') == '1' ? 'checked' : '' }} id="enableuser">
                    <label class="form-check-label small" for="enableuser">{{ __('messages.enabled') }}</label>
                </div>
                <div class="form-check form-switch">
                    <input type="hidden" name="invoice_alert" value="0">
                    <input type="checkbox" name="invoice_alert" class="form-check-input" value="1" {{ old('invoice_alert') ? 'checked' : '' }} id="invoice_alert">
                    <label class="form-check-label small" for="invoice_alert">{{ __('messages.invoice_alert') }}</label>
                </div>
                <div class="form-check form-switch">
                    <input type="hidden" name="email_alert" value="0">
                    <input type="checkbox" name="email_alert" class="form-check-input" value="1" {{ old('email_alert') ? 'checked' : '' }} id="email_alert">
                    <label class="form-check-label small" for="email_alert">{{ __('messages.email_alert') }}</label>
                </div>
                <div class="form-check form-switch">
                    <input type="hidden" name="sms_alert" value="0">
                    <input type="checkbox" name="sms_alert" class="form-check-input" value="1" {{ old('sms_alert') ? 'checked' : '' }} id="sms_alert">
                    <label class="form-check-label small" for="sms_alert">{{ __('messages.sms_alert') }}</label>
                </div>
                <hr class="my-2">
                <div class="form-check form-switch">
                    <input type="hidden" name="edit_ucp_profile" value="0">
                    <input type="checkbox" name="edit_ucp_profile" class="form-check-input" value="1" {{ old('edit_ucp_profile') ? 'checked' : '' }} id="edit_ucp_profile">
                    <label class="form-check-label small" for="edit_ucp_profile">{{ __('messages.edit_ucp_profile') }}</label>
                </div>
                <div class="form-check form-switch">
                    <input type="hidden" name="edit_ucp_password" value="0">
                    <input type="checkbox" name="edit_ucp_password" class="form-check-input" value="1" {{ old('edit_ucp_password') ? 'checked' : '' }} id="edit_ucp_password">
                    <label class="form-check-label small" for="edit_ucp_password">{{ __('messages.edit_ucp_password') }}</label>
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.create_user') }}</button>
        <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
<script>
document.querySelector('[name="acctype"]')?.addEventListener('change', function() {
    var hint = document.getElementById('mac-hint');
    if (!hint) return;
    hint.style.display = this.value == '8' ? 'inline' : 'none';
    document.querySelector('[name="mac"]').required = this.value == '8';
});
document.querySelector('[name="acctype"]')?.dispatchEvent(new Event('change'));
</script>
@endsection
