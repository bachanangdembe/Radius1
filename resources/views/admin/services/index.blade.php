@extends('admin.layouts.app')
@section('title', __('messages.services'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.service_management') }}</h4>
    <a href="{{ route('admin.services.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_service') }}</a>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.name') }}</th>
                        <th>{{ __('messages.type') }}</th>
                        <th>{{ __('messages.price_net') }}</th>
                        <th>{{ __('messages.price_gross') }}</th>
                        <th>{{ __('messages.status') }}</th>
                        <th>{{ __('messages.dl_limit') }}</th>
                        <th>{{ __('messages.ul_limit') }}</th>
                        <th>{{ __('messages.total_limit') }}</th>
                        <th>{{ __('messages.online_time_limit') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($services as $srv)
                        <tr>
                            <td><strong>{{ $srv->srvname }}</strong></td>
                            <td>
                                @php $stypes = [__('messages.prepaid'), __('messages.postpaid'), __('messages.prepaid_card')]; @endphp
                                {{ $stypes[$srv->srctype] ?? __('messages.unknown') }}
                            </td>
                            <td>{{ number_format($srv->price_net, 2) }}</td>
                            <td>{{ number_format($srv->price_gross, 2) }}</td>
                            <td>
                                @if($srv->enable)
                                    <span class="badge badge-success">{{ __('messages.enabled') }}</span>
                                @else
                                    <span class="badge badge-danger">{{ __('messages.disabled') }}</span>
                                @endif
                            </td>
                            <td>{{ $srv->dl_limit ?? __('messages.unlimited') }}</td>
                            <td>{{ $srv->ul_limit ?? __('messages.unlimited') }}</td>
                            <td>{{ $srv->total_limit ?? __('messages.unlimited') }}</td>
                            <td>{{ $srv->online_time_limit ?? __('messages.unlimited') }}</td>
                            <td>
                                <a href="{{ route('admin.services.edit', $srv->srvname) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.services.destroy', $srv->srvname) }}" class="d-inline" onsubmit="return confirm('{{ __("messages.delete_service_confirm", ["name" => $srv->srvname]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="10" class="text-center text-muted py-4">{{ __('messages.no_services_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($services, 'links'))
        <div class="card-footer">
            {{ $services->links() }}
        </div>
    @endif
</div>
@endsection
