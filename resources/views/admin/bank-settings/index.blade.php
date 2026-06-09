@extends('admin.layouts.app')
@section('title', __('messages.bank_settings'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.bank_settings') }}</h4>
    <a href="{{ route('admin.bank-settings.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_bank_setting') }}</a>
</div>
<div class="card mb-4">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.bank-settings.index') }}" class="row g-3">
            <div class="col-md-4">
                <input type="text" name="search" class="form-control" placeholder="{{ __('messages.search_by_bank_name') }}" value="{{ request('search') }}">
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i> {{ __('messages.search') }}</button>
                <a href="{{ route('admin.bank-settings.index') }}" class="btn btn-outline-secondary w-100"><i class="bi bi-x-lg"></i></a>
            </div>
        </form>
    </div>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.bank_name') }}</th>
                        <th>{{ __('messages.account_name') }}</th>
                        <th>{{ __('messages.account_number') }}</th>
                        <th>{{ __('messages.branch') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($bankSettings as $b)
                        <tr>
                            <td><strong>{{ $b->bank_name }}</strong></td>
                            <td>{{ $b->account_name }}</td>
                            <td><code>{{ $b->account_number }}</code></td>
                            <td>{{ $b->branch ?? '-' }}</td>
                            <td>
                                <a href="{{ route('admin.bank-settings.show', $b->id) }}" class="btn btn-sm btn-outline-secondary" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.bank-settings.edit', $b->id) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.bank-settings.destroy', $b->id) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_bank_setting_confirm') }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5" class="text-center text-muted py-4">{{ __('messages.no_bank_settings_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($bankSettings, 'links'))
        <div class="card-footer">
            {{ $bankSettings->links() }}
        </div>
    @endif
</div>
@endsection
