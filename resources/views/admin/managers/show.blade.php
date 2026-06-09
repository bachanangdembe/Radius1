@extends('admin.layouts.app')
@section('title', __('messages.manager_title', ['name' => $manager->managername]))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.manager_title', ['name' => $manager->managername]) }}</h4>
    <div class="d-flex gap-2">
        <a href="{{ route('admin.managers.edit', $manager->managername) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.managers.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="row">
    <div class="col-md-6">
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.account_info') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th>{{ __('messages.username') }}</th><td>{{ $manager->managername }}</td></tr>
                    <tr><th>{{ __('messages.status') }}</th><td>{!! $manager->enable ? '<span class="badge badge-success">'.__('messages.enabled').'</span>' : '<span class="badge badge-danger">'.__('messages.disabled').'</span>' !!}</td></tr>
                    <tr><th>{{ __('messages.balance') }}</th><td>{{ number_format($manager->balance, 2) }}</td></tr>
                    <tr><th>{{ __('messages.payment_type') }}</th><td>{{ ucfirst($manager->payment_type ?? '-') }}</td></tr>
                    <tr><th>{{ __('messages.language') }}</th><td>{{ $manager->language ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.users') }}</th><td>{{ $manager->users_count ?? 'N/A' }}</td></tr>
                    <tr><th>{{ __('messages.invoices') }}</th><td>{{ $manager->invoices_count ?? 'N/A' }}</td></tr>
                </table>
            </div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.personal_info') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th>{{ __('messages.name') }}</th><td>{{ $manager->firstname }} {{ $manager->lastname }}</td></tr>
                    <tr><th>{{ __('messages.company') }}</th><td>{{ $manager->company ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.email') }}</th><td>{{ $manager->email ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.phone') }}</th><td>{{ $manager->phone ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.mobile') }}</th><td>{{ $manager->mobile ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.address') }}</th><td>{{ $manager->address ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.city_state_zip') }}</th><td>{{ $manager->city ?? '-' }} / {{ $manager->state ?? '-' }} / {{ $manager->zip ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.country') }}</th><td>{{ $manager->country ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.vat_id') }}</th><td>{{ $manager->vatid ?? '-' }}</td></tr>
                </table>
            </div>
        </div>
    </div>
</div>
<div class="card mb-4">
    <div class="card-header">{{ __('messages.permissions') }}</div>
    <div class="card-body">
        @php
            $permLabels = [
                'list_users'=>__('messages.perm_list_users'), 'register_users'=>__('messages.perm_register_users'), 'edit_users'=>__('messages.perm_edit_users'), 'delete_users'=>__('messages.perm_delete_users'),
                'access_all_users'=>__('messages.perm_access_all_users'), 'edit_privileged_user_data'=>__('messages.perm_edit_privileged_user_data'), 'edit_mac_address'=>__('messages.perm_edit_mac_address'),
                'list_online_users'=>__('messages.perm_list_online_users'), 'disconnect_users'=>__('messages.perm_disconnect_users'),
                'list_services'=>__('messages.perm_list_services'), 'register_services'=>__('messages.perm_register_services'), 'edit_services'=>__('messages.perm_edit_services'), 'delete_services'=>__('messages.perm_delete_services'),
                'maintain_aps'=>__('messages.perm_maintain_aps'),
                'card_system_ias'=>__('messages.perm_card_system_ias'),
                'access_invoices'=>__('messages.perm_access_invoices'), 'access_all_invoices'=>__('messages.perm_access_all_invoices'), 'edit_invoices'=>__('messages.perm_edit_invoices'), 'enable_canceling_invoices'=>__('messages.perm_cancel_invoices'),
                'billing_functions'=>__('messages.perm_billing_functions'), 'allow_negative_balance'=>__('messages.perm_allow_negative_balance'), 'allow_discount_prices'=>__('messages.perm_allow_discount_prices'),
                'list_managers'=>__('messages.perm_list_managers'), 'register_managers'=>__('messages.perm_register_managers'), 'edit_managers'=>__('messages.perm_edit_managers'), 'delete_managers'=>__('messages.perm_delete_managers'),
                'overall_traffic_report'=>__('messages.perm_traffic_report'), 'connection_report'=>__('messages.perm_connection_report'), 'accounting_summary'=>__('messages.perm_accounting_summary'),
            ];
        @endphp
        <div class="row">
            @foreach($permLabels as $field => $label)
                <div class="col-md-3 mb-2">
                    @if($manager->$field)
                        <span class="text-success"><i class="bi bi-check-circle-fill"></i></span>
                    @else
                        <span class="text-danger"><i class="bi bi-x-circle-fill"></i></span>
                    @endif
                    {{ $label }}
                </div>
            @endforeach
        </div>
    </div>
</div>
@if($manager->comment)
<div class="card mb-4">
    <div class="card-header">{{ __('messages.comment') }}</div>
    <div class="card-body">{{ $manager->comment }}</div>
</div>
@endif
@endsection
