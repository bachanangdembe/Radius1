@extends('admin.layouts.app')
@section('title', 'User Management')
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.user_management') }}</h4>
    @if(auth('manager')->user()->register_users)
    <a href="{{ route('admin.users.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_user') }}</a>
    @endif
</div>
<div class="card mb-4">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.users.index') }}" class="row g-3">
            <div class="col-md-4">
                <input type="text" name="search" class="form-control" placeholder="{{ __('messages.search_username_name_email') }}" value="{{ request('search') }}">
            </div>
            <div class="col-md-2">
                <select name="acctype" class="form-select">
                    <option value="">{{ __('messages.all_account_types') }}</option>
                    <option value="0" {{ request('acctype') == '0' ? 'selected' : '' }}>{{ __('messages.regular') }}</option>
                    <option value="1" {{ request('acctype') == '1' ? 'selected' : '' }}>{{ __('messages.mac_only') }}</option>
                    <option value="2" {{ request('acctype') == '2' ? 'selected' : '' }}>{{ __('messages.card') }}</option>
                    <option value="3" {{ request('acctype') == '3' ? 'selected' : '' }}>{{ __('messages.mt_acl') }}</option>
                    <option value="4" {{ request('acctype') == '4' ? 'selected' : '' }}>{{ __('messages.classic_prepaid') }}</option>
                    <option value="5" {{ request('acctype') == '5' ? 'selected' : '' }}>{{ __('messages.staros_acl') }}</option>
                    <option value="6" {{ request('acctype') == '6' ? 'selected' : '' }}>{{ __('messages.ias') }}</option>
                    <option value="7" {{ request('acctype') == '7' ? 'selected' : '' }}>{{ __('messages.docsis') }}</option>
                    <option value="8" {{ request('acctype') == '8' ? 'selected' : '' }}>{{ __('messages.dhcp') }}</option>
                </select>
            </div>
            <div class="col-md-2">
                <select name="service" class="form-select">
                    <option value="">{{ __('messages.all_services') }}</option>
                    @foreach($services ?? [] as $srv)
                        <option value="{{ $srv->srvname }}" {{ request('service') == $srv->srvname ? 'selected' : '' }}>{{ $srv->srvname }}</option>
                    @endforeach
                </select>
            </div>
            <div class="col-md-2">
                <select name="owner" class="form-select">
                    @if(auth('manager')->user()->access_all_users)
                        <option value="">{{ __('messages.all_owners') }}</option>
                        @foreach($managers ?? [] as $mgr)
                            <option value="{{ $mgr->managername }}" {{ request('owner') == $mgr->managername ? 'selected' : '' }}>{{ $mgr->managername }}</option>
                        @endforeach
                    @else
                        <option value="{{ auth('manager')->user()->managername }}" selected>{{ auth('manager')->user()->managername }}</option>
                    @endif
                </select>
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i> {{ __('messages.search') }}</button>
                <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary w-100"><i class="bi bi-x-lg"></i></a>
            </div>
        </form>
    </div>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover mb-0" style="font-size:0.85rem">
                <thead>
                    <tr>
                        <th class="table-col-sno">{{ __('messages.s_no') }}</th>
                        <th class="table-col-sort" onclick="window.location='{{ request()->fullUrlWithQuery(['sort' => 'username', 'dir' => request('sort') === 'username' && request('dir') === 'asc' ? 'desc' : 'asc']) }}'">{{ __('messages.username') }} {!! request('sort') === 'username' ? (request('dir') === 'asc' ? '&#9650;' : '&#9660;') : '' !!}</th>
                        <th class="table-col-sort" onclick="window.location='{{ request()->fullUrlWithQuery(['sort' => 'firstname', 'dir' => request('sort') === 'firstname' && request('dir') === 'asc' ? 'desc' : 'asc']) }}'">{{ __('messages.name') }} {!! request('sort') === 'firstname' ? (request('dir') === 'asc' ? '&#9650;' : '&#9660;') : '' !!}</th>
                        <th>{{ __('messages.email') }}</th>
                        <th>{{ __('messages.mobile') }}</th>
                        <th>{{ __('messages.service') }}</th>
                        <th class="table-col-owner table-col-sort" onclick="window.location='{{ request()->fullUrlWithQuery(['sort' => 'owner', 'dir' => request('sort') === 'owner' && request('dir') === 'asc' ? 'desc' : 'asc']) }}'">{{ __('messages.owner') }} {!! request('sort') === 'owner' ? (request('dir') === 'asc' ? '&#9650;' : '&#9660;') : '' !!}</th>
                        <th class="table-col-status">{{ __('messages.status') }}</th>
                        <th class="table-col-sort" onclick="window.location='{{ request()->fullUrlWithQuery(['sort' => 'expiration', 'dir' => request('sort') === 'expiration' && request('dir') === 'asc' ? 'desc' : 'asc']) }}'">{{ __('messages.expiration') }} {!! request('sort') === 'expiration' ? (request('dir') === 'asc' ? '&#9650;' : '&#9660;') : '' !!}</th>
                        <th class="table-col-sort" onclick="window.location='{{ request()->fullUrlWithQuery(['sort' => 'createdon', 'dir' => request('sort') === 'createdon' && request('dir') === 'asc' ? 'desc' : 'asc']) }}'">{{ __('messages.registered') }} {!! request('sort') === 'createdon' ? (request('dir') === 'asc' ? '&#9650;' : '&#9660;') : '' !!}</th>
                        <th class="table-col-actions">{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($users as $user)
                        @php
                            $isOnline = $user->online_count > 0;
                            $isGraced = !is_null($user->graced_at);
                            $isExpired = !$isGraced && $user->expiration && now() > $user->expiration;
                            if ($isOnline) {
                                $rowClass = 'table-info';
                            } elseif ($isGraced) {
                                $rowClass = 'table-warning';
                            } elseif ($isExpired) {
                                $rowClass = 'table-danger text-muted';
                            } elseif (!$user->enableuser) {
                                $rowClass = 'table-danger text-muted';
                            } else {
                                $rowClass = '';
                            }
                        @endphp
                        <tr class="{{ $rowClass }}">
                            <td class="table-col-sno">{{ $users->firstItem() + $loop->index }}</td>
                            <td><a href="{{ route('admin.users.show', $user->username) }}" class="text-decoration-none {{ $isOnline ? 'text-info fw-bold' : ($isGraced ? 'text-warning' : ($isExpired ? 'text-danger' : ($user->enableuser ? '' : 'text-muted'))) }}">{{ $user->username }}</a></td>
                            <td>{{ $user->firstname }} {{ $user->lastname }}</td>
                            <td>{{ $user->email ?? '-' }}</td>
                            <td>{{ $user->mobile ?? '-' }}</td>
                            <td>{{ $user->service ?? '-' }}</td>
                            <td class="table-col-owner">{{ $user->owner ?? '-' }}</td>
                            <td class="table-col-status">
                                @if($isOnline)
                                    <span class="badge bg-info text-white"><i class="bi bi-wifi"></i> {{ __('messages.online') }}</span>
                                @elseif($isGraced)
                                    <span class="badge bg-warning text-dark"><i class="bi bi-clock-history"></i> {{ __('messages.graced') }}</span>
                                @elseif($isExpired)
                                    <span class="badge bg-danger"><i class="bi bi-clock"></i> {{ __('messages.expired') }}</span>
                                @elseif($user->enableuser)
                                    <span class="badge bg-success"><i class="bi bi-check-circle"></i> {{ __('messages.enabled') }}</span>
                                @else
                                    <span class="badge bg-danger"><i class="bi bi-x-circle"></i> {{ __('messages.disabled') }}</span>
                                @endif
                            </td>
                            <td>
                                @if($user->expiration)
                                    <span class="{{ $isGraced ? 'text-warning fw-bold' : ($isExpired ? 'text-danger fw-bold' : '') }}">{{ $user->expiration->format('Y-m-d') }}</span>
                                @else
                                    -
                                @endif
                            </td>
                            <td>{{ $user->createdon ? \Carbon\Carbon::parse($user->createdon)->format('Y-m-d') : '-' }}</td>
                            <td class="table-col-actions">
                                <div class="d-flex gap-1">
                                <a href="{{ route('admin.users.show', $user->username) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                @if($isOnline && auth('manager')->user()->maintain_aps)
                                    @php
                                        $activeSession = $user->radaccts()->whereNull('acctstoptime')->first();
                                        $disconnectNas = $activeSession && $activeSession->nasipaddress
                                            ? \App\Models\Nas::where('nasipaddress', $activeSession->nasipaddress)
                                                ->orWhere('nasname', $activeSession->nasipaddress)
                                                ->where('enable_mtik_api', true)
                                                ->first()
                                            : null;
                                    @endphp
                                    @if($disconnectNas)
                                    <form method="POST" action="{{ route('admin.mikrotik.disconnect', $user->username) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.disconnect_confirm', ['username' => $user->username]) }}')">
                                        @csrf
                                        <input type="hidden" name="nas_id" value="{{ $disconnectNas->nasname }}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.disconnect') }}"><i class="bi bi-power"></i></button>
                                    </form>
                                    @endif
                                @endif
                                @if($user->expiration && $user->expiration < now() && !$user->graced_at && auth('manager')->user()->edit_users)
                                <button type="button" class="btn btn-sm btn-outline-warning" title="{{ __('messages.apply_grace') }}" data-bs-toggle="modal" data-bs-target="#graceModal" data-action="{{ route('admin.users.grace', $user->username) }}"><i class="bi bi-clock-history"></i></button>
                                @endif
                                @if(auth('manager')->user()->edit_users)
                                <a href="{{ route('admin.users.edit', $user->username) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                @endif
                                @if(auth('manager')->user()->delete_users)
                                <form method="POST" action="{{ route('admin.users.destroy', $user->username) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.confirm_delete_user', ['username' => $user->username]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                                @endif
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="11" class="text-center text-muted py-4">{{ __('messages.no_users_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($users, 'links'))
        <div class="card-footer">
            {{ $users->links() }}
        </div>
    @endif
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
</script>
@endsection
