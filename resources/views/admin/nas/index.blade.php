@extends('admin.layouts.app')
@section('title', __('messages.nas_devices'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.nas_devices') }}</h4>
    <a href="{{ route('admin.nas.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_nas') }}</a>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.name') }}</th>
                        <th>{{ __('messages.ip_address') }}</th>
                        <th>{{ __('messages.type') }}</th>
                        <th>{{ __('messages.secret') }}</th>
                        <th>{{ __('messages.description') }}</th>
                        <th>{{ __('messages.api_status') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($nas_devices as $nas)
                        <tr>
                            <td><strong>{{ $nas->nasname }}</strong></td>
                            <td>{{ $nas->nasipaddress ?? '-' }}</td>
                            <td><span class="badge badge-info">{{ $nas->type ?? 'Mikrotik' }}</span></td>
                            <td>{{ $nas->secret ? str_repeat('*', strlen($nas->secret)) : '-' }}</td>
                            <td>{{ $nas->description ?? '-' }}</td>
                            <td>
                                @if($nas->enable_mtik_api)
                                    <span class="badge badge-success">{{ __('messages.api_enabled') }}</span>
                                @else
                                    <span class="badge badge-secondary">{{ __('messages.api_disabled') }}</span>
                                @endif
                            </td>
                            <td>
                                <a href="{{ route('admin.nas.edit', $nas->nasname) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.nas.destroy', $nas->nasname) }}" class="d-inline" onsubmit="return confirm('{{ __("messages.delete_nas_confirm", ["name" => $nas->nasname]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="text-center text-muted py-4">{{ __('messages.no_nas_devices_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($nas_devices, 'links'))
        <div class="card-footer">
            {{ $nas_devices->links() }}
        </div>
    @endif
</div>
@endsection
