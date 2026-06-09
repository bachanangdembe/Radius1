@extends('admin.layouts.app')
@section('title', __('messages.cmts_devices'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.cmts_devices') }}</h4>
    <a href="{{ route('admin.cmts.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_cmts') }}</a>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.cmts_name') }}</th>
                        <th>{{ __('messages.ip_address') }}</th>
                        <th>{{ __('messages.snmp_community') }}</th>
                        <th>{{ __('messages.description') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($cmts as $c)
                        <tr>
                            <td><strong>{{ $c->cmtsname }}</strong></td>
                            <td>{{ $c->cmtsipaddress ?? '-' }}</td>
                            <td>{{ $c->snmp_community ?? '-' }}</td>
                            <td>{{ $c->description ?? '-' }}</td>
                            <td>
                                <a href="{{ route('admin.cmts.show', $c->cmtsname) }}" class="btn btn-sm btn-outline-info" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.cmts.edit', $c->cmtsname) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.cmts.destroy', $c->cmtsname) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_cmts_confirm', ['name' => $c->cmtsname]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5" class="text-center text-muted py-4">{{ __('messages.no_cmts_devices_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($cmts, 'links'))
        <div class="card-footer">
            {{ $cmts->links() }}
        </div>
    @endif
</div>
@endsection
