@extends('admin.layouts.app')
@section('title', __('messages.ip_pools'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.ip_pools') }}</h4>
    <a href="{{ route('admin.ip-pools.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_ip_pool') }}</a>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.pool_name') }}</th>
                        <th>{{ __('messages.first_ip') }}</th>
                        <th>{{ __('messages.last_ip') }}</th>
                        <th>{{ __('messages.next_pool') }}</th>
                        <th>{{ __('messages.type') }}</th>
                        <th>{{ __('messages.description') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($ipPools as $ipPool)
                        <tr>
                            <td><strong>{{ $ipPool->poolname }}</strong></td>
                            <td>{{ $ipPool->first_ip ?? '-' }}</td>
                            <td>{{ $ipPool->last_ip ?? '-' }}</td>
                            <td>{{ $ipPool->next_pool ?? '-' }}</td>
                            <td><span class="badge badge-info">{{ $ipPool->type ?? 'N/A' }}</span></td>
                            <td>{{ $ipPool->description ?? '-' }}</td>
                            <td>
                                <a href="{{ route('admin.ip-pools.show', $ipPool->poolname) }}" class="btn btn-sm btn-outline-info" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.ip-pools.edit', $ipPool->poolname) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.ip-pools.destroy', $ipPool->poolname) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_ip_pool_confirm', ['name' => $ipPool->poolname]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7" class="text-center text-muted py-4">{{ __('messages.no_ip_pools_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($ipPools, 'links'))
        <div class="card-footer">
            {{ $ipPools->links() }}
        </div>
    @endif
</div>
@endsection
