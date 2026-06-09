@extends('admin.layouts.app')
@section('title', __('messages.managers'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.manager_management') }}</h4>
    <a href="{{ route('admin.managers.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_manager') }}</a>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.username') }}</th>
                        <th>{{ __('messages.name') }}</th>
                        <th>{{ __('messages.email') }}</th>
                        <th>{{ __('messages.balance') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.permissions') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($managers as $mgr)
                        <tr>
                            <td><strong>{{ $mgr->managername }}</strong></td>
                            <td>{{ $mgr->firstname }} {{ $mgr->lastname }}</td>
                            <td>{{ $mgr->email ?? '-' }}</td>
                            <td>{{ number_format($mgr->balance, 2) }}</td>
                            <td>
                                @if($mgr->enable)
                                    <span class="badge badge-success">{{ __('messages.enabled') }}</span>
                                @else
                                    <span class="badge badge-danger">{{ __('messages.disabled') }}</span>
                                @endif
                            </td>
                            <td>
                                @php
                                    $permFields = ['list_users','register_users','edit_users','delete_users','access_all_users','edit_privileged_user_data','edit_mac_address','list_online_users','disconnect_users','list_services','register_services','edit_services','delete_services','maintain_aps','card_system_ias','access_invoices','access_all_invoices','edit_invoices','enable_canceling_invoices','billing_functions','allow_negative_balance','allow_discount_prices','list_managers','register_managers','edit_managers','delete_managers','overall_traffic_report','connection_report','accounting_summary'];
                                    $count = 0;
                                    foreach ($permFields as $f) { if ($mgr->$f) $count++; }
                                @endphp
                                <span class="badge badge-info">{{ $count }} / {{ count($permFields) }}</span>
                            </td>
                            <td>
                                <a href="{{ route('admin.managers.show', $mgr->managername) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.managers.edit', $mgr->managername) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.managers.destroy', $mgr->managername) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.confirm_delete_manager', ['name' => $mgr->managername]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="text-center text-muted py-4">{{ __('messages.no_managers_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($managers, 'links'))
        <div class="card-footer">
            {{ $managers->links() }}
        </div>
    @endif
</div>
@endsection
