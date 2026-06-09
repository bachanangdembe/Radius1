@extends('ucp.layouts.app')
@section('title', __('messages.profile'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-2">
    <h4 class="mb-0 fw-bold">
        <i class="fas fa-user text-primary me-2"></i>{{ __('messages.my_profile') }}
    </h4>
</div>

<div class="row g-2">
    <div class="col-lg-6">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-edit me-2 text-primary"></i>{{ __('messages.edit_profile') }}
            </div>
            <div class="card-body">
                <form method="POST" action="{{ route('ucp.profile') }}">
                    @csrf
                    <div class="row g-2">
                        <div class="col-md-6">
                            <label for="firstname" class="form-label">{{ __('messages.first_name') }}</label>
                            <input type="text" id="firstname" name="firstname" class="form-control" value="{{ old('firstname', $user->firstname) }}" {{ $user->edit_ucp_profile ? '' : 'disabled' }}>
                        </div>
                        <div class="col-md-6">
                            <label for="lastname" class="form-label">{{ __('messages.last_name') }}</label>
                            <input type="text" id="lastname" name="lastname" class="form-control" value="{{ old('lastname', $user->lastname) }}" {{ $user->edit_ucp_profile ? '' : 'disabled' }}>
                        </div>
                        <div class="col-md-6">
                            <label for="email" class="form-label">{{ __('messages.email') }}</label>
                            <input type="email" id="email" name="email" class="form-control @error('email') is-invalid @enderror" value="{{ old('email', $user->email) }}" {{ $user->edit_ucp_profile ? '' : 'disabled' }}>
                            @error('email')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>
                        <div class="col-md-6">
                            <label for="phone" class="form-label">{{ __('messages.phone') }}</label>
                            <input type="text" id="phone" name="phone" class="form-control" value="{{ old('phone', $user->phone) }}" {{ $user->edit_ucp_profile ? '' : 'disabled' }}>
                        </div>
                        <div class="col-md-6">
                            <label for="mobile" class="form-label">{{ __('messages.mobile') }}</label>
                            <input type="text" id="mobile" name="mobile" class="form-control" value="{{ old('mobile', $user->mobile) }}" {{ $user->edit_ucp_profile ? '' : 'disabled' }}>
                        </div>
                        <div class="col-md-6">
                            <label for="city" class="form-label">{{ __('messages.city') }}</label>
                            <input type="text" id="city" name="city" class="form-control" value="{{ old('city', $user->city) }}" {{ $user->edit_ucp_profile ? '' : 'disabled' }}>
                        </div>
                        <div class="col-12">
                            <label for="address" class="form-label">{{ __('messages.address') }}</label>
                            <textarea id="address" name="address" class="form-control" rows="2" {{ $user->edit_ucp_profile ? '' : 'disabled' }}>{{ old('address', $user->address) }}</textarea>
                        </div>
                    </div>
                    @if($user->edit_ucp_profile)
                    <button type="submit" class="btn btn-primary mt-2">
                        <i class="fas fa-save me-1"></i>{{ __('messages.save_changes') }}
                    </button>
                    @endif
                </form>
            </div>
        </div>
    </div>

    <div class="col-lg-6">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-lock me-2 text-primary"></i>{{ __('messages.change_password') }}
            </div>
            <div class="card-body">
                <form method="POST" action="{{ route('ucp.password') }}">
                    @csrf
                    <div class="mb-2">
                        <label for="current_password" class="form-label">{{ __('messages.current_password') }}</label>
                        <input type="password" id="current_password" name="current_password" class="form-control @error('current_password') is-invalid @enderror" {{ $user->edit_ucp_password ? 'required' : 'disabled' }}>
                        @error('current_password')<div class="invalid-feedback">{{ $message }}</div>@enderror
                    </div>
                    <div class="mb-2">
                        <label for="new_password" class="form-label">{{ __('messages.new_password') }}</label>
                        <input type="password" id="new_password" name="new_password" class="form-control @error('new_password') is-invalid @enderror" {{ $user->edit_ucp_password ? 'required' : 'disabled' }}>
                        @error('new_password')<div class="invalid-feedback">{{ $message }}</div>@enderror
                    </div>
                    <div class="mb-2">
                        <label for="new_password_confirmation" class="form-label">{{ __('messages.confirm_new_password') }}</label>
                        <input type="password" id="new_password_confirmation" name="new_password_confirmation" class="form-control" {{ $user->edit_ucp_password ? 'required' : 'disabled' }}>
                    </div>
                    @if($user->edit_ucp_password)
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-key me-1"></i>{{ __('messages.change_password') }}
                    </button>
                    @endif
                </form>
            </div>
        </div>
    </div>
</div>

<div class="row g-2 mt-2">
    <div class="col-12">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-wallet me-2 text-primary"></i>{{ __('messages.balance') }}
            </div>
            <div class="card-body">
                <div class="d-flex align-items-center justify-content-between">
                    <div>
                        <strong class="fs-4 {{ $user->deposit > 0 ? 'text-success' : 'text-muted' }}">{{ number_format($user->deposit, 2) }}</strong>
                        <span class="text-muted ms-2 small">{{ __('messages.use_balance_desc') }}</span>
                    </div>
                    @if($user->deposit > 0 && $user->servicePlan && $user->servicePlan->price_gross > 0)
                        <form method="POST" action="{{ route('ucp.use-balance') }}">
                            @csrf
                            <button type="submit" class="btn btn-success">
                                <i class="fas fa-check-circle me-1"></i>{{ __('messages.use_balance') }}
                            </button>
                        </form>
                    @endif
                </div>
            </div>
        </div>
    </div>
</div>

<div class="row g-2 mt-2">
    <div class="col-12">
        <div class="card">
            <div class="card-header">
                <i class="fas fa-file-invoice me-2 text-primary"></i>{{ __('messages.invoices') }}
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead>
                            <tr>
                                <th>{{ __('messages.invoice_no') }}</th>
                                <th>{{ __('messages.date') }}</th>
                                <th>{{ __('messages.description') }}</th>
                                <th>{{ __('messages.amount') }}</th>
                                <th>{{ __('messages.status') }}</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse($invoices as $inv)
                                <tr>
                                    <td>{{ $inv->inv_number ?? $inv->id }}</td>
                                    <td>{{ $inv->inv_date ? $inv->inv_date->format('Y-m-d') : $inv->created_at->format('Y-m-d') }}</td>
                                    <td>{{ Str::limit($inv->description, 40) ?? '-' }}</td>
                                    <td>{{ number_format($inv->price_gross, 2) }}</td>
                                    <td>
                                        @if($inv->paid)
                                            <span class="badge badge-paid"><i class="fas fa-check-circle me-1"></i>{{ __('messages.paid') }}</span>
                                        @else
                                            <span class="badge badge-unpaid"><i class="fas fa-clock me-1"></i>{{ __('messages.unpaid') }}</span>
                                        @endif
                                    </td>
                                    <td>
                                        <a href="{{ route('ucp.invoice-show', $inv->id) }}" class="btn btn-sm btn-outline-primary">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                    </td>
                                </tr>
                            @empty
                                <tr>
                                    <td colspan="6" class="text-center text-muted py-4">{{ __('messages.no_invoices_found') }}</td>
                                </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
            @if($invoices->count() > 0)
            <div class="card-footer text-end">
                <a href="{{ route('ucp.invoices') }}" class="btn btn-sm btn-outline-primary">
                    <i class="fas fa-arrow-right me-1"></i>{{ __('messages.view_all') }}
                </a>
            </div>
            @endif
        </div>
    </div>
</div>
@endsection
