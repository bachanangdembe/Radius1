@extends('admin.layouts.app')
@section('title', __('messages.access_points'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.access_points') }}</h4>
    <a href="{{ route('admin.ap.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_access_point') }}</a>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.ap_name') }}</th>
                        <th>{{ __('messages.ip_address') }}</th>
                        <th>{{ __('messages.access_mode') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($accessPoints as $accessPoint)
                        <tr>
                            <td><strong>{{ $accessPoint->apname }}</strong></td>
                            <td>{{ $accessPoint->apipaddress ?? '-' }}</td>
                            <td><span class="badge badge-info">{{ $accessPoint->accessmode ?? __('messages.n_a') }}</span></td>
                            <td>
                                @if($accessPoint->enable)
                                    <span class="badge badge-success">{{ __('messages.enabled') }}</span>
                                @else
                                    <span class="badge badge-danger">{{ __('messages.disabled') }}</span>
                                @endif
                            </td>
                            <td>
                                <a href="{{ route('admin.ap.show', $accessPoint->apname) }}" class="btn btn-sm btn-outline-info" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.ap.edit', $accessPoint->apname) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.ap.destroy', $accessPoint->apname) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_access_point_confirm', ['name' => $accessPoint->apname]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5" class="text-center text-muted py-4">{{ __('messages.no_access_points_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($accessPoints, 'links'))
        <div class="card-footer">
            {{ $accessPoints->links() }}
        </div>
    @endif
</div>
@endsection
