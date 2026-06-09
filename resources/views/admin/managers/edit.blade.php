@extends('admin.layouts.app')
@section('title', __('messages.edit_manager'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_manager') }}: {{ $manager->managername }}</h4>
    <a href="{{ route('admin.managers.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.managers.update', $manager->managername) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.login_credentials') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.managername') }}</label>
                    <input type="text" class="form-control" value="{{ $manager->managername }}" disabled>
                    <input type="hidden" name="managername" value="{{ $manager->managername }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.password_leave_empty_to_keep') }}</label>
                    <input type="password" name="password" class="form-control @error('password') is-invalid @enderror">
                    @error('password')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4 d-flex align-items-end">
                    <div class="form-check form-switch">
                        <input type="hidden" name="enable" value="0">
                        <input type="checkbox" name="enable" class="form-check-input" value="1" {{ old('enable', $manager->enable) ? 'checked' : '' }} id="enable">
                        <label class="form-check-label" for="enable">{{ __('messages.enabled') }}</label>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.personal_info') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.first_name') }}</label>
                    <input type="text" name="firstname" class="form-control" value="{{ old('firstname', $manager->firstname) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.last_name') }}</label>
                    <input type="text" name="lastname" class="form-control" value="{{ old('lastname', $manager->lastname) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.company') }}</label>
                    <input type="text" name="company" class="form-control" value="{{ old('company', $manager->company) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.email') }}</label>
                    <input type="email" name="email" class="form-control" value="{{ old('email', $manager->email) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.phone') }}</label>
                    <input type="text" name="phone" class="form-control" value="{{ old('phone', $manager->phone) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.mobile') }}</label>
                    <input type="text" name="mobile" class="form-control" value="{{ old('mobile', $manager->mobile) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.address') }}</label>
                    <textarea name="address" class="form-control" rows="2">{{ old('address', $manager->address) }}</textarea>
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.city') }}</label>
                    <input type="text" name="city" class="form-control" value="{{ old('city', $manager->city) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.state') }}</label>
                    <input type="text" name="state" class="form-control" value="{{ old('state', $manager->state) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.zip') }}</label>
                    <input type="text" name="zip" class="form-control" value="{{ old('zip', $manager->zip) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.country') }}</label>
                    <input type="text" name="country" class="form-control" value="{{ old('country', $manager->country) }}">
                </div>
                <div class="col-md-2">
                    <label class="form-label">{{ __('messages.vat_id') }}</label>
                    <input type="text" name="vatid" class="form-control" value="{{ old('vatid', $manager->vatid) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.balance') }}</label>
                    <input type="number" step="0.01" name="balance" class="form-control" value="{{ old('balance', $manager->balance) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.payment_type') }}</label>
                    <select name="payment_type" class="form-select">
                        <option value="cash" {{ old('payment_type', $manager->payment_type) == 'cash' ? 'selected' : '' }}>{{ __('messages.cash') }}</option>
                        <option value="bank" {{ old('payment_type', $manager->payment_type) == 'bank' ? 'selected' : '' }}>{{ __('messages.bank') }}</option>
                        <option value="online" {{ old('payment_type', $manager->payment_type) == 'online' ? 'selected' : '' }}>{{ __('messages.online') }}</option>
                    </select>
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.language') }}</label>
                    <input type="text" name="language" class="form-control" value="{{ old('language', $manager->language ?? 'English') }}">
                </div>
                <div class="col-md-12">
                    <label class="form-label">{{ __('messages.comment') }}</label>
                    <textarea name="comment" class="form-control" rows="2">{{ old('comment', $manager->comment) }}</textarea>
                </div>
            </div>
        </div>
    </div>
    <div class="card mb-4">
        <div class="card-header">
            <div class="d-flex justify-content-between align-items-center">
                <span>{{ __('messages.permissions') }}</span>
                <div class="d-flex gap-2">
                    <button type="button" class="btn btn-sm btn-outline-info" onclick="setRole('superadmin')">{{ __('messages.superadmin') }}</button>
                    <button type="button" class="btn btn-sm btn-outline-primary" onclick="setRole('manager')">{{ __('messages.manager_role') }}</button>
                    <button type="button" class="btn btn-sm btn-outline-warning" onclick="setRole('reseller')">{{ __('messages.reseller') }}</button>
                </div>
            </div>
        </div>
        <div class="card-body">
            <div class="row">
                <div class="col-md-4">
                    <h6 class="text-muted mb-3">{{ __('messages.user_management') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="list_users" value="0">
                        <input type="checkbox" name="list_users" class="form-check-input perm-checkbox" value="1" {{ old('list_users', $manager->list_users) ? 'checked' : '' }} id="list_users">
                        <label class="form-check-label" for="list_users">{{ __('messages.perm_list_users') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="register_users" value="0">
                        <input type="checkbox" name="register_users" class="form-check-input perm-checkbox" value="1" {{ old('register_users', $manager->register_users) ? 'checked' : '' }} id="register_users">
                        <label class="form-check-label" for="register_users">{{ __('messages.perm_register_users') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="edit_users" value="0">
                        <input type="checkbox" name="edit_users" class="form-check-input perm-checkbox" value="1" {{ old('edit_users', $manager->edit_users) ? 'checked' : '' }} id="edit_users">
                        <label class="form-check-label" for="edit_users">{{ __('messages.perm_edit_users') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="delete_users" value="0">
                        <input type="checkbox" name="delete_users" class="form-check-input perm-checkbox" value="1" {{ old('delete_users', $manager->delete_users) ? 'checked' : '' }} id="delete_users">
                        <label class="form-check-label" for="delete_users">{{ __('messages.perm_delete_users') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="access_all_users" value="0">
                        <input type="checkbox" name="access_all_users" class="form-check-input perm-checkbox" value="1" {{ old('access_all_users', $manager->access_all_users) ? 'checked' : '' }} id="access_all_users">
                        <label class="form-check-label" for="access_all_users">{{ __('messages.perm_access_all_users') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="edit_privileged_user_data" value="0">
                        <input type="checkbox" name="edit_privileged_user_data" class="form-check-input perm-checkbox" value="1" {{ old('edit_privileged_user_data', $manager->edit_privileged_user_data) ? 'checked' : '' }} id="edit_privileged_user_data">
                        <label class="form-check-label" for="edit_privileged_user_data">{{ __('messages.perm_edit_privileged_user_data') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="edit_mac_address" value="0">
                        <input type="checkbox" name="edit_mac_address" class="form-check-input perm-checkbox" value="1" {{ old('edit_mac_address', $manager->edit_mac_address) ? 'checked' : '' }} id="edit_mac_address">
                        <label class="form-check-label" for="edit_mac_address">{{ __('messages.perm_edit_mac_address') }}</label>
                    </div>
                    <h6 class="text-muted mb-3 mt-4">{{ __('messages.online_users') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="list_online_users" value="0">
                        <input type="checkbox" name="list_online_users" class="form-check-input perm-checkbox" value="1" {{ old('list_online_users', $manager->list_online_users) ? 'checked' : '' }} id="list_online_users">
                        <label class="form-check-label" for="list_online_users">{{ __('messages.perm_list_online_users') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="disconnect_users" value="0">
                        <input type="checkbox" name="disconnect_users" class="form-check-input perm-checkbox" value="1" {{ old('disconnect_users', $manager->disconnect_users) ? 'checked' : '' }} id="disconnect_users">
                        <label class="form-check-label" for="disconnect_users">{{ __('messages.perm_disconnect_users') }}</label>
                    </div>
                </div>
                <div class="col-md-4">
                    <h6 class="text-muted mb-3">{{ __('messages.services') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="list_services" value="0">
                        <input type="checkbox" name="list_services" class="form-check-input perm-checkbox" value="1" {{ old('list_services', $manager->list_services) ? 'checked' : '' }} id="list_services">
                        <label class="form-check-label" for="list_services">{{ __('messages.perm_list_services') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="register_services" value="0">
                        <input type="checkbox" name="register_services" class="form-check-input perm-checkbox" value="1" {{ old('register_services', $manager->register_services) ? 'checked' : '' }} id="register_services">
                        <label class="form-check-label" for="register_services">{{ __('messages.perm_register_services') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="edit_services" value="0">
                        <input type="checkbox" name="edit_services" class="form-check-input perm-checkbox" value="1" {{ old('edit_services', $manager->edit_services) ? 'checked' : '' }} id="edit_services">
                        <label class="form-check-label" for="edit_services">{{ __('messages.perm_edit_services') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="delete_services" value="0">
                        <input type="checkbox" name="delete_services" class="form-check-input perm-checkbox" value="1" {{ old('delete_services', $manager->delete_services) ? 'checked' : '' }} id="delete_services">
                        <label class="form-check-label" for="delete_services">{{ __('messages.perm_delete_services') }}</label>
                    </div>
                    <h6 class="text-muted mb-3 mt-4">{{ __('messages.infrastructure') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="maintain_aps" value="0">
                        <input type="checkbox" name="maintain_aps" class="form-check-input perm-checkbox" value="1" {{ old('maintain_aps', $manager->maintain_aps) ? 'checked' : '' }} id="maintain_aps">
                        <label class="form-check-label" for="maintain_aps">{{ __('messages.perm_maintain_aps') }}</label>
                    </div>
                    <h6 class="text-muted mb-3 mt-4">{{ __('messages.cards_ias') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="card_system_ias" value="0">
                        <input type="checkbox" name="card_system_ias" class="form-check-input perm-checkbox" value="1" {{ old('card_system_ias', $manager->card_system_ias) ? 'checked' : '' }} id="card_system_ias">
                        <label class="form-check-label" for="card_system_ias">{{ __('messages.perm_card_system_ias') }}</label>
                    </div>
                </div>
                <div class="col-md-4">
                    <h6 class="text-muted mb-3">{{ __('messages.billing') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="access_invoices" value="0">
                        <input type="checkbox" name="access_invoices" class="form-check-input perm-checkbox" value="1" {{ old('access_invoices', $manager->access_invoices) ? 'checked' : '' }} id="access_invoices">
                        <label class="form-check-label" for="access_invoices">{{ __('messages.perm_access_invoices') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="access_all_invoices" value="0">
                        <input type="checkbox" name="access_all_invoices" class="form-check-input perm-checkbox" value="1" {{ old('access_all_invoices', $manager->access_all_invoices) ? 'checked' : '' }} id="access_all_invoices">
                        <label class="form-check-label" for="access_all_invoices">{{ __('messages.perm_access_all_invoices') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="edit_invoices" value="0">
                        <input type="checkbox" name="edit_invoices" class="form-check-input perm-checkbox" value="1" {{ old('edit_invoices', $manager->edit_invoices) ? 'checked' : '' }} id="edit_invoices">
                        <label class="form-check-label" for="edit_invoices">{{ __('messages.perm_edit_invoices') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="enable_canceling_invoices" value="0">
                        <input type="checkbox" name="enable_canceling_invoices" class="form-check-input perm-checkbox" value="1" {{ old('enable_canceling_invoices', $manager->enable_canceling_invoices) ? 'checked' : '' }} id="enable_canceling_invoices">
                        <label class="form-check-label" for="enable_canceling_invoices">{{ __('messages.perm_cancel_invoices') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="billing_functions" value="0">
                        <input type="checkbox" name="billing_functions" class="form-check-input perm-checkbox" value="1" {{ old('billing_functions', $manager->billing_functions) ? 'checked' : '' }} id="billing_functions">
                        <label class="form-check-label" for="billing_functions">{{ __('messages.perm_billing_functions') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="allow_negative_balance" value="0">
                        <input type="checkbox" name="allow_negative_balance" class="form-check-input perm-checkbox" value="1" {{ old('allow_negative_balance', $manager->allow_negative_balance) ? 'checked' : '' }} id="allow_negative_balance">
                        <label class="form-check-label" for="allow_negative_balance">{{ __('messages.perm_allow_negative_balance') }}</label>
                    </div>
                    <h6 class="text-muted mb-3 mt-4">{{ __('messages.discounts') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="allow_discount_prices" value="0">
                        <input type="checkbox" name="allow_discount_prices" class="form-check-input perm-checkbox" value="1" {{ old('allow_discount_prices', $manager->allow_discount_prices) ? 'checked' : '' }} id="allow_discount_prices">
                        <label class="form-check-label" for="allow_discount_prices">{{ __('messages.perm_allow_discount_prices') }}</label>
                    </div>
                    <h6 class="text-muted mb-3 mt-4">{{ __('messages.reports') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="overall_traffic_report" value="0">
                        <input type="checkbox" name="overall_traffic_report" class="form-check-input perm-checkbox" value="1" {{ old('overall_traffic_report', $manager->overall_traffic_report) ? 'checked' : '' }} id="overall_traffic_report">
                        <label class="form-check-label" for="overall_traffic_report">{{ __('messages.perm_traffic_report') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="connection_report" value="0">
                        <input type="checkbox" name="connection_report" class="form-check-input perm-checkbox" value="1" {{ old('connection_report', $manager->connection_report) ? 'checked' : '' }} id="connection_report">
                        <label class="form-check-label" for="connection_report">{{ __('messages.perm_connection_report') }}</label>
                    </div>
                    <div class="form-check mb-2">
                        <input type="hidden" name="accounting_summary" value="0">
                        <input type="checkbox" name="accounting_summary" class="form-check-input perm-checkbox" value="1" {{ old('accounting_summary', $manager->accounting_summary) ? 'checked' : '' }} id="accounting_summary">
                        <label class="form-check-label" for="accounting_summary">{{ __('messages.perm_accounting_summary') }}</label>
                    </div>
                    <h6 class="text-muted mb-3 mt-4">{{ __('messages.system') }}</h6>
                    <div class="form-check mb-2">
                        <input type="hidden" name="list_managers" value="0">
                        <input type="checkbox" name="list_managers" class="form-check-input perm-checkbox" value="1" {{ old('list_managers', $manager->list_managers) ? 'checked' : '' }} id="list_managers">
                        <label class="form-check-label" for="list_managers">{{ __('messages.perm_list_managers') }}</label>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_manager') }}</button>
        <a href="{{ route('admin.managers.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
<script>
function setRole(role) {
    const all = document.querySelectorAll('.perm-checkbox');
    all.forEach(cb => { cb.checked = false; });
    if (role === 'superadmin') {
        all.forEach(cb => { cb.checked = true; });
    } else if (role === 'manager') {
        document.querySelectorAll('#list_users, #register_users, #edit_users, #delete_users, #list_online_users, #disconnect_users, #access_invoices, #access_all_invoices, #edit_invoices, #enable_canceling_invoices, #billing_functions, #list_services, #register_services, #edit_services, #delete_services, #card_system_ias, #overall_traffic_report, #connection_report, #accounting_summary, #edit_mac_address').forEach(cb => { if(cb) cb.checked = true; });
    } else if (role === 'reseller') {
        document.querySelectorAll('#list_users, #register_users, #edit_users, #access_invoices, #billing_functions').forEach(cb => { if(cb) cb.checked = true; });
    }
}
</script>
@endsection
