@extends('admin.layouts.app')
@section('title', 'User Details')
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.user') }}: {{ $user->username }}</h4>
    <div>
        @if($user->expiration && $user->expiration < now() && !$user->graced_at && auth('manager')->user()->edit_users)
        <button type="button" class="btn btn-outline-warning" data-bs-toggle="modal" data-bs-target="#graceModal" data-action="{{ route('admin.users.grace', $user->username) }}"><i class="bi bi-clock-history"></i> {{ __('messages.apply_grace') }}</button>
        @endif
        @if(auth('manager')->user()->edit_users)
        <a href="{{ route('admin.users.edit', $user->username) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        @endif
        @if(auth('manager')->user()->delete_users)
        <form method="POST" action="{{ route('admin.users.destroy', $user->username) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.confirm_delete_user', ['username' => $user->username]) }}')">
            @csrf
            @method('DELETE')
            <button type="submit" class="btn btn-danger"><i class="bi bi-trash"></i> {{ __('messages.delete') }}</button>
        </form>
        @endif
        <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="row">
    <div class="col-md-6">
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.account_info') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th style="width:180px">{{ __('messages.username') }}</th><td>{{ $user->username }}</td></tr>
                    <tr><th>{{ __('messages.status') }}</th><td>
                        @if($user->graced_at)
                            <span class="badge bg-warning text-dark"><i class="bi bi-clock-history"></i> {{ __('messages.graced') }}</span>
                        @elseif($user->expiration && $user->expiration < now())
                            <span class="badge bg-danger"><i class="bi bi-clock"></i> {{ __('messages.expired') }}</span>
                        @elseif($user->enableuser)
                            <span class="badge badge-success">{{ __('messages.enabled') }}</span>
                        @else
                            <span class="badge badge-danger">{{ __('messages.disabled') }}</span>
                        @endif
                    </td></tr>
                    <tr><th>{{ __('messages.account_type') }}</th><td>@php $types = [__('messages.regular'), __('messages.mac_only'), __('messages.card'), __('messages.mt_acl'), __('messages.classic_prepaid'), __('messages.staros_acl'), __('messages.ias'), __('messages.docsis'), __('messages.dhcp')]; @endphp {{ $types[$user->acctype] ?? __('messages.unknown') }}</td></tr>
                    <tr><th>{{ __('messages.service') }}</th><td>{{ $user->service ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.group') }}</th><td>{{ $user->groupname ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.owner') }}</th><td>{{ $user->owner ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.created_on') }}</th><td>{{ $user->createdon ? $user->createdon->format('Y-m-d H:i') : '-' }}</td></tr>
                    <tr><th>{{ __('messages.expiration') }}</th><td>{{ $user->expiration ? $user->expiration->format('Y-m-d') : '-' }}</td></tr>
                    <tr><th>{{ __('messages.deposit') }}</th><td>{{ number_format($user->deposit, 2) }}</td></tr>
                </table>
            </div>
        </div>
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.network') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th style="width:180px">{{ __('messages.ip_address') }}</th><td>{{ $user->static_ip ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.mac_address') }}</th><td>{{ $user->mac ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.simultaneous_use') }}</th><td>{{ $user->simuse ?? '0' }}</td></tr>
                    <tr><th>{{ __('messages.ip_pool') }}</th><td>{{ $user->servicePlan?->ippool ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.caller_id') }}</th><td>{{ $user->callerid ?? '-' }}</td></tr>
                </table>
            </div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.personal_details') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th style="width:180px">{{ __('messages.first_name') }}</th><td>{{ $user->firstname ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.last_name') }}</th><td>{{ $user->lastname ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.company') }}</th><td>{{ $user->company ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.email') }}</th><td>{{ $user->email ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.mobile') }}</th><td>{{ $user->mobile ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.address') }}</th><td>{{ $user->address ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.city') }}</th><td>{{ $user->city ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.state') }}</th><td>{{ $user->state ?? '-' }}</td></tr>
                    <tr><th>{{ __('messages.country') }}</th><td>{{ $user->country ?? '-' }}</td></tr>
                </table>
            </div>
        </div>
        <div class="card mb-4">
            <div class="card-header">{{ __('messages.alerts') }}</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th style="width:180px">{{ __('messages.invoice_alert') }}</th><td>@if($user->invoice_alert)<span class="badge badge-success">{{ __('messages.on') }}</span>@else<span class="badge badge-secondary">{{ __('messages.off') }}</span>@endif</td></tr>
                    <tr><th>{{ __('messages.email_alert') }}</th><td>@if($user->email_alert)<span class="badge badge-success">{{ __('messages.on') }}</span>@else<span class="badge badge-secondary">{{ __('messages.off') }}</span>@endif</td></tr>
                    <tr><th>{{ __('messages.sms_alert') }}</th><td>@if($user->sms_alert)<span class="badge badge-success">{{ __('messages.on') }}</span>@else<span class="badge badge-secondary">{{ __('messages.off') }}</span>@endif</td></tr>
                    <tr><th>{{ __('messages.language') }}</th><td>{{ $user->language ?? __('messages.english') }}</td></tr>
                </table>
            </div>
        </div>
    </div>
</div>
@if($user->comment)
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.comment') }}</div>
        <div class="card-body">
            <p class="mb-0">{{ $user->comment }}</p>
        </div>
    </div>
@endif
@if(auth('manager')->user()->access_invoices)
    @php
        $totalUnpaid = $invoices->where('paid', false)->sum('price_gross');
    @endphp
    <div class="card mb-4">
        <div class="card-header d-flex justify-content-between align-items-center">
            <span>{{ __('messages.invoice_balance') }}</span>
            @if(auth('manager')->user()->billing_functions)
            <a href="#" class="btn btn-sm btn-success" data-bs-toggle="modal" data-bs-target="#topupModal"><i class="bi bi-arrow-up-circle"></i> {{ __('messages.top_up') }}</a>
            @endif
        </div>
        <div class="card-body">
            <div class="row text-center">
                <div class="col-4">
                    <div class="fs-4 fw-bold text-info">{{ number_format($user->deposit, 2) }}</div>
                    <div class="small text-muted">{{ __('messages.deposit') }}</div>
                </div>
                <div class="col-4">
                    <div class="fs-4 fw-bold {{ $totalUnpaid > 0 ? 'text-danger' : 'text-success' }}">{{ number_format($totalUnpaid, 2) }}</div>
                    <div class="small text-muted">{{ __('messages.unpaid') }}</div>
                </div>
                <div class="col-4">
                    <div class="fs-4 fw-bold {{ $user->deposit - $totalUnpaid < 0 ? 'text-danger' : 'text-success' }}">{{ number_format($user->deposit - $totalUnpaid, 2) }}</div>
                    <div class="small text-muted">{{ __('messages.net_balance') }}</div>
                </div>
            </div>
        </div>
    </div>
    @if($invoices->count() > 0)
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.invoices') }} ({{ $invoices->count() }})</div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-striped mb-0">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>{{ __('messages.invoice_no') }}</th>
                            <th>{{ __('messages.date') }}</th>
                            <th>{{ __('messages.description') }}</th>
                            <th>{{ __('messages.amount') }}</th>
                            <th>{{ __('messages.status') }}</th>
                            <th>{{ __('messages.actions') }}</th>
                        </tr>
                    </thead>
                    <tbody>
                        @foreach($invoices as $inv)
                            <tr>
                                <td>{{ $inv->id }}</td>
                                <td>{{ $inv->inv_number ?? $inv->id }}</td>
                                <td>{{ $inv->inv_date ? $inv->inv_date->format('Y-m-d') : '-' }}</td>
                                <td>{{ Str::limit($inv->description, 40) ?? '-' }}</td>
                                <td>{{ number_format($inv->price_gross, 2) }}</td>
                                <td>@if($inv->paid)<span class="badge badge-success">{{ __('messages.paid') }}</span>@else<span class="badge badge-warning">{{ __('messages.unpaid') }}</span>@endif</td>
                                <td>
                                    <a href="{{ route('admin.invoices.show', $inv->id) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                    <a href="{{ route('admin.invoices.download', $inv->id) }}" class="btn btn-sm btn-outline-info" title="{{ __('messages.download') }}" target="_blank"><i class="bi bi-download"></i></a>
                                </td>
                            </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </div>
    </div>
@endif
@endif
@if(auth('manager')->user()->accounting_summary && $radaccts->count() > 0)
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.accounting_sessions') }} ({{ $radaccts->count() }})</div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-striped mb-0">
                    <thead>
                        <tr>
                            <th>{{ __('messages.session_id') }}</th>
                            <th>{{ __('messages.nas_ip') }}</th>
                            <th>{{ __('messages.start') }}</th>
                            <th>{{ __('messages.stop') }}</th>
                            <th>{{ __('messages.download') }}</th>
                            <th>{{ __('messages.upload') }}</th>
                            <th>{{ __('messages.total') }}</th>
                            @if(auth('manager')->user()->maintain_aps)
                            <th>{{ __('messages.actions') }}</th>
                            @endif
                        </tr>
                    </thead>
                    <tbody>
                        @foreach($radaccts as $acct)
                            @php
                                $isActive = is_null($acct->acctstoptime);
                                $disconnectNas = null;
                                if ($isActive && auth('manager')->user()->maintain_aps && $acct->nasipaddress) {
                                    $disconnectNas = \App\Models\Nas::where('nasipaddress', $acct->nasipaddress)
                                        ->orWhere('nasname', $acct->nasipaddress)
                                        ->where('enable_mtik_api', true)
                                        ->first();
                                }
                            @endphp
                            <tr>
                                <td>{{ $acct->acctsessionid ?? '-' }}</td>
                                <td>{{ $acct->nasipaddress ?? '-' }}</td>
                                <td>{{ $acct->acctstarttime ? $acct->acctstarttime->format('Y-m-d H:i') : '-' }}</td>
                                <td>{{ $acct->acctstoptime ? $acct->acctstoptime->format('Y-m-d H:i') : __('messages.active') }}</td>
                                <td>{{ $acct->acctinputoctets ? number_format($acct->acctinputoctets / 1024 / 1024, 2) : 0 }} {{ __('messages.mb') }}</td>
                                <td>{{ $acct->acctoutputoctets ? number_format($acct->acctoutputoctets / 1024 / 1024, 2) : 0 }} {{ __('messages.mb') }}</td>
                                <td>{{ $acct->acctinputoctets && $acct->acctoutputoctets ? number_format(($acct->acctinputoctets + $acct->acctoutputoctets) / 1024 / 1024, 2) : 0 }} {{ __('messages.mb') }}</td>
                                @if(auth('manager')->user()->maintain_aps)
                                <td>
                                    @if($isActive && $disconnectNas)
                                    <form method="POST" action="{{ route('admin.mikrotik.disconnect', $user->username) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.disconnect_confirm', ['username' => $user->username]) }}')">
                                        @csrf
                                        <input type="hidden" name="nas_id" value="{{ $disconnectNas->nasname }}">
                                        <button type="submit" class="btn btn-sm btn-danger" title="{{ __('messages.disconnect') }}"><i class="bi bi-power"></i></button>
                                    </form>
                                    @else
                                    <span class="text-muted">-</span>
                                    @endif
                                </td>
                                @endif
                            </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </div>
    </div>
@endif
<div class="d-flex gap-2 mb-4 flex-wrap">
    @if(auth('manager')->user()->edit_users)
    <a href="{{ route('admin.users.edit', $user->username) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
    @endif
    @if(auth('manager')->user()->delete_users)
    <form method="POST" action="{{ route('admin.users.destroy', $user->username) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.confirm_delete_user', ['username' => $user->username]) }}')">
        @csrf
        @method('DELETE')
        <button type="submit" class="btn btn-danger"><i class="bi bi-trash"></i> {{ __('messages.delete') }}</button>
    </form>
    @endif
    @if(auth('manager')->user()->billing_functions)
    <a href="#" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#addCreditModal"><i class="bi bi-cash"></i> {{ __('messages.add_credit') }}</a>
    <a href="#" class="btn btn-outline-success" data-bs-toggle="modal" data-bs-target="#topupModal"><i class="bi bi-arrow-up-circle"></i> {{ __('messages.top_up') }}</a>
    <a href="#" class="btn btn-outline-warning" data-bs-toggle="modal" data-bs-target="#redeemCardModal"><i class="bi bi-credit-card"></i> {{ __('messages.redeem_card') }}</a>
    @endif
    @if(auth('manager')->user()->edit_users)
    <a href="#" class="btn btn-info text-white" data-bs-toggle="modal" data-bs-target="#changeServiceModal"><i class="bi bi-arrow-repeat"></i> {{ __('messages.change_service') }}</a>
    @endif
</div>
<div class="modal fade" id="addCreditModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="POST" action="{{ route('admin.invoices.store') }}">
                @csrf
                <div class="modal-header">
                    <h5 class="modal-title">{{ __('messages.add_credit_for', ['username' => $user->username]) }}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" style="filter: invert(1);"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="username" value="{{ $user->username }}">
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.amount') }}</label>
                        <input type="number" step="0.01" name="price_gross" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.description') }}</label>
                        <input type="text" name="description" class="form-control" value="{{ __('messages.credit_added') }}">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">{{ __('messages.cancel') }}</button>
                    <button type="submit" class="btn btn-primary">{{ __('messages.add_credit') }}</button>
                </div>
            </form>
        </div>
    </div>
</div>
<div class="modal fade" id="topupModal" tabindex="-1">
    <div class="modal-dialog">
        <form method="POST" action="{{ route('admin.users.topup', $user->username) }}">
            @csrf
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">{{ __('messages.top_up_for', ['username' => $user->username]) }}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.service') }}</label>
                        <input type="text" class="form-control" value="{{ $user->service ?? '-' }} ({{ $user->servicePlan?->price_gross ?? __('messages.n_a') }})" readonly>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.amount') }}</label>
                        <input type="number" step="0.01" name="amount" class="form-control" value="{{ $user->servicePlan?->price_gross ?? '' }}" readonly>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.description') }}</label>
                        <input type="text" name="description" class="form-control" value="{{ __('messages.top_up') }}">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">{{ __('messages.cancel') }}</button>
                    <button type="submit" class="btn btn-success"><i class="bi bi-arrow-up-circle"></i> {{ __('messages.top_up') }}</button>
                </div>
            </div>
        </form>
    </div>
</div>
<div class="modal fade" id="redeemCardModal" tabindex="-1">
    <div class="modal-dialog">
        <form method="POST" action="{{ route('admin.users.redeem-card', $user->username) }}">
            @csrf
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">{{ __('messages.redeem_card_heading') }}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.pin') }} <span class="text-danger">*</span></label>
                        <input type="text" name="pin" class="form-control" required autocomplete="off">
                    </div>
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.card_password') }} <span class="text-danger">*</span></label>
                        <input type="text" name="password" class="form-control" required autocomplete="off">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">{{ __('messages.cancel') }}</button>
                    <button type="submit" class="btn btn-warning"><i class="bi bi-credit-card"></i> {{ __('messages.redeem_card') }}</button>
                </div>
            </div>
        </form>
    </div>
</div>
<div class="modal fade" id="changeServiceModal" tabindex="-1">
    <div class="modal-dialog">
        <form method="POST" action="{{ route('admin.users.change-service', $user->username) }}">
            @csrf
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">{{ __('messages.change_service_for', ['username' => $user->username]) }}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.current_service') }}</label>
                        <input type="text" class="form-control" value="{{ $user->service ?? '-' }}" readonly>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">{{ __('messages.new_service') }}</label>
                        <select name="service" id="newService" class="form-select" required>
                            <option value="">{{ __('messages.select_service') }}</option>
                            @foreach($services ?? [] as $srv)
                                <option value="{{ $srv->srvname }}" {{ $user->service == $srv->srvname ? 'disabled' : '' }}>{{ $srv->srvname }} ({{ number_format($srv->price_gross, 2) }})</option>
                            @endforeach
                        </select>
                    </div>
                    <div id="serviceChangeWarning" class="alert alert-warning d-none mb-0">
                        <i class="bi bi-exclamation-triangle"></i> {{ __('messages.service_change_warning') }}
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">{{ __('messages.cancel') }}</button>
                    <button type="submit" class="btn btn-info text-white"><i class="bi bi-arrow-repeat"></i> {{ __('messages.change_service') }}</button>
                </div>
            </div>
        </form>
    </div>
</div>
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
document.getElementById('changeServiceModal').addEventListener('change', function (event) {
    if (event.target.id === 'newService') {
        var warning = document.getElementById('serviceChangeWarning');
        if (event.target.value) {
            warning.classList.remove('d-none');
        } else {
            warning.classList.add('d-none');
        }
    }
});
document.getElementById('changeServiceModal').addEventListener('show.bs.modal', function () {
    document.getElementById('newService').value = '';
    document.getElementById('serviceChangeWarning').classList.add('d-none');
});
</script>
@endsection
