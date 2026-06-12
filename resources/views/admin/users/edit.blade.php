@extends('admin.layouts.app')
@section('title', 'Edit User')
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_user') }}: {{ $user->username }}</h4>
    <div>
        <a href="{{ route('admin.users.show', $user->username) }}" class="btn btn-outline-info"><i class="bi bi-eye"></i> {{ __('messages.view') }}</a>
        @if($user->expiration && $user->expiration < now() && !$user->graced_at && auth('manager')->user()->edit_users)
        <button type="button" class="btn btn-outline-warning" data-bs-toggle="modal" data-bs-target="#graceModal" data-action="{{ route('admin.users.grace', $user->username) }}"><i class="bi bi-clock-history"></i> {{ __('messages.apply_grace') }}</button>
        @endif
        <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.users.update', $user->username) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.account_info') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.username') }}</label>
                    <input type="text" class="form-control" value="{{ $user->username }}" disabled>
                    <input type="hidden" name="username" value="{{ $user->username }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.password_keep_current') }}</label>
                    <input type="password" name="password" class="form-control @error('password') is-invalid @enderror">
                    @error('password')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.confirm_password') }}</label>
                    <input type="password" name="password_confirmation" class="form-control">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.account_type') }}</label>
                    <select name="acctype" class="form-select @error('acctype') is-invalid @enderror">
                        <option value="0" {{ old('acctype', $user->acctype) == '0' ? 'selected' : '' }}>{{ __('messages.regular') }}</option>
                        <option value="1" {{ old('acctype', $user->acctype) == '1' ? 'selected' : '' }}>{{ __('messages.mac_only') }}</option>
                        <option value="2" {{ old('acctype', $user->acctype) == '2' ? 'selected' : '' }}>{{ __('messages.card') }}</option>
                        <option value="3" {{ old('acctype', $user->acctype) == '3' ? 'selected' : '' }}>{{ __('messages.mt_acl') }}</option>
                        <option value="4" {{ old('acctype', $user->acctype) == '4' ? 'selected' : '' }}>{{ __('messages.classic_prepaid') }}</option>
                        <option value="5" {{ old('acctype', $user->acctype) == '5' ? 'selected' : '' }}>{{ __('messages.staros_acl') }}</option>
                        <option value="6" {{ old('acctype', $user->acctype) == '6' ? 'selected' : '' }}>{{ __('messages.ias') }}</option>
                        <option value="7" {{ old('acctype', $user->acctype) == '7' ? 'selected' : '' }}>{{ __('messages.docsis') }}</option>
                        <option value="8" {{ old('acctype', $user->acctype) == '8' ? 'selected' : '' }}>{{ __('messages.dhcp') }}</option>
                    </select>
                    @error('acctype')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.personal_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.first_name') }}</label>
                    <input type="text" name="firstname" class="form-control @error('firstname') is-invalid @enderror" value="{{ old('firstname', $user->firstname) }}">
                    @error('firstname')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.last_name') }}</label>
                    <input type="text" name="lastname" class="form-control @error('lastname') is-invalid @enderror" value="{{ old('lastname', $user->lastname) }}">
                    @error('lastname')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.company') }}</label>
                    <input type="text" name="company" class="form-control @error('company') is-invalid @enderror" value="{{ old('company', $user->company) }}">
                    @error('company')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.email') }}</label>
                    <input type="email" name="email" class="form-control @error('email') is-invalid @enderror" value="{{ old('email', $user->email) }}">
                    @error('email')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.owner') }}</label>
                    @php $isSuper = auth('manager')->user()->username === 'admin' || auth('manager')->user()->access_all_users; @endphp
                    @if($isSuper)
                    <select name="owner" class="form-select @error('owner') is-invalid @enderror">
                        @foreach($managers ?? [] as $mgr)
                            <option value="{{ $mgr->managername }}" {{ old('owner', $user->owner ?? auth('manager')->user()->managername) == $mgr->managername ? 'selected' : '' }}>{{ $mgr->managername }}</option>
                        @endforeach
                    </select>
                    @else
                    <input type="text" class="form-control" value="{{ $user->owner ?? auth('manager')->user()->managername }}" disabled>
                    <input type="hidden" name="owner" value="{{ $user->owner ?? auth('manager')->user()->managername }}">
                    @endif
                    @error('owner')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.mobile') }}</label>
                    <input type="text" name="mobile" class="form-control @error('mobile') is-invalid @enderror" value="{{ old('mobile', $user->mobile) }}">
                    @error('mobile')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.address') }}</label>
                    <textarea name="address" class="form-control @error('address') is-invalid @enderror" rows="2">{{ old('address', $user->address) }}</textarea>
                    @error('address')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.city') }}</label>
                    <input type="text" name="city" class="form-control @error('city') is-invalid @enderror" value="{{ old('city', $user->city) }}">
                    @error('city')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.state') }}</label>
                    <input type="text" name="state" class="form-control @error('state') is-invalid @enderror" value="{{ old('state', $user->state) }}">
                    @error('state')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.country') }}</label>
                    <input type="text" name="country" class="form-control @error('country') is-invalid @enderror" value="{{ old('country', $user->country) }}">
                    @error('country')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>

            </div>
        </div>
    </div>
    @php $canEditPrivileged = auth('manager')->user()->edit_privileged_user_data; @endphp
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.service_limits') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.service') }}</label>
                    @if($canEditPrivileged)
                    <select name="service" class="form-select @error('service') is-invalid @enderror">
                        @foreach($services ?? [] as $srv)
                            <option value="{{ $srv->srvname }}" {{ old('service', $user->service) == $srv->srvname ? 'selected' : '' }}>{{ $srv->srvname }}</option>
                        @endforeach
                    </select>
                    @else
                    <input type="text" class="form-control" value="{{ $user->service ?? '-' }}" disabled>
                    @endif
                    @error('service')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.group') }}</label>
                    @if($canEditPrivileged)
                    <select name="groupname" class="form-select @error('groupname') is-invalid @enderror">
                        @foreach($groups ?? [] as $g)
                            <option value="{{ $g->groupname }}" {{ old('groupname', $user->groupname) == $g->groupname ? 'selected' : '' }}>{{ $g->groupname }}</option>
                        @endforeach
                    </select>
                    @else
                    <input type="text" class="form-control" value="{{ $user->groupname ?? '-' }}" disabled>
                    @endif
                    @error('groupname')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.expiration') }}</label>
                    @if($canEditPrivileged)
                    <input type="date" name="expiration" class="form-control @error('expiration') is-invalid @enderror" value="{{ old('expiration', $user->expiration?->format('Y-m-d')) }}">
                    @else
                    <input type="text" class="form-control" value="{{ $user->expiration?->format('Y-m-d') ?? '-' }}" disabled>
                    @endif
                    @error('expiration')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.deposit') }}</label>
                    @if($canEditPrivileged)
                    <input type="number" step="0.01" name="deposit" class="form-control @error('deposit') is-invalid @enderror" value="{{ old('deposit', $user->deposit) }}">
                    @else
                    <input type="text" class="form-control" value="{{ number_format($user->deposit, 2) }}" disabled>
                    @endif
                    @error('deposit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.static_ip') }}</label>
                    @if($canEditPrivileged)
                    <input type="text" name="static_ip" class="form-control @error('static_ip') is-invalid @enderror" value="{{ old('static_ip', $user->static_ip) }}" placeholder="0.0.0.0">
                    @else
                    <input type="text" class="form-control" value="{{ $user->static_ip ?? '-' }}" disabled>
                    @endif
                    @error('static_ip')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.mac_address') }} <span id="mac-hint" class="text-danger fw-bold" style="display:none">*</span></label>
                    @php $canEditMac = auth('manager')->user()->edit_mac_address; @endphp
                    @if($canEditMac)
                    <input type="text" name="mac" class="form-control @error('mac') is-invalid @enderror" value="{{ old('mac', $user->mac) }}" placeholder="xx:xx:xx:xx:xx:xx">
                    @else
                    <input type="text" class="form-control" value="{{ $user->mac ?? '-' }}" disabled>
                    @endif
                    @error('mac')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.online_time_limit') }}</label>
                    @if($canEditPrivileged)
                    <input type="number" name="online_time_limit" class="form-control @error('online_time_limit') is-invalid @enderror" value="{{ old('online_time_limit', $user->online_time_limit) }}">
                    @else
                    <input type="text" class="form-control" value="{{ $user->online_time_limit ?? '-' }}" disabled>
                    @endif
                    @error('online_time_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.simultaneous_use') }}</label>
                    @if($canEditPrivileged)
                    <input type="number" name="simuse" class="form-control @error('simuse') is-invalid @enderror" value="{{ old('simuse', $user->simuse) }}" min="0">
                    @else
                    <input type="text" class="form-control" value="{{ $user->simuse ?? '0' }}" disabled>
                    @endif
                    @error('simuse')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.dl_rate') }}</label>
                    @if($canEditPrivileged)
                    <input type="number" name="dl_rate" class="form-control @error('dl_rate') is-invalid @enderror" value="{{ old('dl_rate', $user->dl_rate) }}">
                    @else
                    <input type="text" class="form-control" value="{{ $user->dl_rate ?? '-' }}" disabled>
                    @endif
                    @error('dl_rate')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.ul_rate') }}</label>
                    @if($canEditPrivileged)
                    <input type="number" name="ul_rate" class="form-control @error('ul_rate') is-invalid @enderror" value="{{ old('ul_rate', $user->ul_rate) }}">
                    @else
                    <input type="text" class="form-control" value="{{ $user->ul_rate ?? '-' }}" disabled>
                    @endif
                    @error('ul_rate')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">{{ __('messages.contact_alerts') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-12">
                    <label class="form-label">{{ __('messages.comment') }}</label>
                    <textarea name="comment" class="form-control @error('comment') is-invalid @enderror" rows="2">{{ old('comment', $user->comment) }}</textarea>
                    @error('comment')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch">
                        <input type="hidden" name="enableuser" value="0">
                        <input type="checkbox" name="enableuser" class="form-check-input" value="1" {{ old('enableuser', $user->enableuser) ? 'checked' : '' }} id="enableuser">
                        <label class="form-check-label" for="enableuser">{{ __('messages.enabled') }}</label>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch">
                        <input type="hidden" name="invoice_alert" value="0">
                        <input type="checkbox" name="invoice_alert" class="form-check-input" value="1" {{ old('invoice_alert', $user->invoice_alert) ? 'checked' : '' }} id="invoice_alert">
                        <label class="form-check-label" for="invoice_alert">{{ __('messages.invoice_alert') }}</label>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch">
                        <input type="hidden" name="email_alert" value="0">
                        <input type="checkbox" name="email_alert" class="form-check-input" value="1" {{ old('email_alert', $user->email_alert) ? 'checked' : '' }} id="email_alert">
                        <label class="form-check-label" for="email_alert">{{ __('messages.email_alert') }}</label>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch">
                        <input type="hidden" name="sms_alert" value="0">
                        <input type="checkbox" name="sms_alert" class="form-check-input" value="1" {{ old('sms_alert', $user->sms_alert) ? 'checked' : '' }} id="sms_alert">
                        <label class="form-check-label" for="sms_alert">{{ __('messages.sms_alert') }}</label>
                    </div>
                </div>
            </div>
            <hr class="my-2">
            <div class="row g-3">
                <div class="col-md-3">
                    <div class="form-check form-switch">
                        <input type="hidden" name="edit_ucp_profile" value="0">
                        <input type="checkbox" name="edit_ucp_profile" class="form-check-input" value="1" {{ old('edit_ucp_profile', $user->edit_ucp_profile) ? 'checked' : '' }} id="edit_ucp_profile">
                        <label class="form-check-label" for="edit_ucp_profile">{{ __('messages.edit_ucp_profile') }}</label>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="form-check form-switch">
                        <input type="hidden" name="edit_ucp_password" value="0">
                        <input type="checkbox" name="edit_ucp_password" class="form-check-input" value="1" {{ old('edit_ucp_password', $user->edit_ucp_password) ? 'checked' : '' }} id="edit_ucp_password">
                        <label class="form-check-label" for="edit_ucp_password">{{ __('messages.edit_ucp_password') }}</label>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_user') }}</button>
        <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>

<div class="modal fade" id="graceModal" tabindex="-1">
    <div class="modal-dialog">
        <form method="POST" id="graceForm">
            @csrf
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">{{ __('messages.apply_grace_period') }}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <p class="mb-2">{{ __('messages.grace_period_description') }}</p>
                    <textarea name="grace_comment" class="form-control" rows="3" placeholder="{{ __('messages.grace_reason_placeholder') }}" required></textarea>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">{{ __('messages.cancel') }}</button>
                    <button type="submit" class="btn btn-warning"><i class="bi bi-clock-history"></i> {{ __('messages.apply_grace') }}</button>
                </div>
            </div>
        </form>
    </div>
</div>

<script>
document.getElementById('graceModal').addEventListener('show.bs.modal', function (event) {
    var button = event.relatedTarget;
    document.getElementById('graceForm').action = button.getAttribute('data-action');
});
document.querySelector('[name="acctype"]')?.addEventListener('change', function() {
    var hint = document.getElementById('mac-hint');
    if (!hint) return;
    hint.style.display = this.value == '8' ? 'inline' : 'none';
    var macInput = document.querySelector('[name="mac"]');
    if (macInput) macInput.required = this.value == '8';
});
document.querySelector('[name="acctype"]')?.dispatchEvent(new Event('change'));
</script>
@endsection
