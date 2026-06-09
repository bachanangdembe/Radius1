@extends('admin.layouts.app')
@section('title', __('messages.ias_template') . ': ' . $template->iasname)
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.ias_template') }}: {{ $template->iasname }}</h4>
    <div class="d-flex gap-2">
        <a href="{{ route('admin.ias.edit', $template->iasname) }}" class="btn btn-primary"><i class="bi bi-pencil"></i> {{ __('messages.edit') }}</a>
        <a href="{{ route('admin.ias.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
    </div>
</div>
<div class="card">
    <div class="card-body">
        <div class="row g-4">
            <div class="col-md-6">
                <table class="table table-borderless mb-0">
                    <tr>
                        <th class="text-muted" style="width: 40%">{{ __('messages.name') }}</th>
                        <td><strong>{{ $template->iasname }}</strong></td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.price') }}</th>
                        <td>{{ number_format($template->price, 2) }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.service') }}</th>
                        <td>{{ $template->servicename ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.status') }}</th>
                        <td>
                            @if($template->enable)
                                <span class="badge badge-success">{{ __('messages.enabled') }}</span>
                            @else
                                <span class="badge badge-danger">{{ __('messages.disabled') }}</span>
                            @endif
                        </td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.expiration_date') }}</th>
                        <td>{{ $template->expiration_date ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.expiration_type') }}</th>
                        <td>{{ $template->expiration_type ?? '-' }}</td>
                    </tr>
                </table>
            </div>
            <div class="col-md-6">
                <table class="table table-borderless mb-0">
                    <tr>
                        <th class="text-muted" style="width: 40%">{{ __('messages.dl_limit') }}</th>
                        <td>{{ $template->dl_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.ul_limit') }}</th>
                        <td>{{ $template->ul_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.total_limit') }}</th>
                        <td>{{ $template->total_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.online_time_limit') }}</th>
                        <td>{{ $template->online_time_limit ?? __('messages.unlimited') }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.available_time') }}</th>
                        <td>{{ $template->available_time ?? '-' }}</td>
                    </tr>
                    <tr>
                        <th class="text-muted">{{ __('messages.simuse') }}</th>
                        <td>{{ $template->simuse ?? '-' }}</td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
