@extends('admin.layouts.app')
@section('title', __('messages.connection_tracking'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.connection_tracking') }}</h4>
</div>
<div class="card mb-3">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.reports.connections') }}" class="row g-3">
            <div class="col-md-4">
                <label class="form-label">{{ __('messages.username') }}</label>
                <input type="text" name="username" class="form-control" value="{{ request('username') }}" placeholder="{{ __('messages.username') }}...">
            </div>
            <div class="col-md-4 d-flex align-items-end">
                <button type="submit" class="btn btn-primary"><i class="bi bi-search"></i> {{ __('messages.filter') }}</button>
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
                        <th>{{ __('messages.username') }}</th>
                        <th>{{ __('messages.source_ip_port') }}</th>
                        <th>{{ __('messages.dest_ip_port') }}</th>
                        <th>{{ __('messages.protocol') }}</th>
                        <th>{{ __('messages.timestamp') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($connections as $c)
                        <tr>
                            <td><strong>{{ $c->username }}</strong></td>
                            <td>{{ $c->source_ip }}:{{ $c->source_port ?? '' }}</td>
                            <td>{{ $c->dest_ip }}:{{ $c->dest_port ?? '' }}</td>
                            <td>{{ $c->protocol ?? '-' }}</td>
                            <td>{{ $c->timestamp ?? $c->created_at ?? '-' }}</td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5" class="text-center text-muted py-4">{{ __('messages.no_connections_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($connections, 'links'))
        <div class="card-footer">{{ $connections->links() }}</div>
    @endif
</div>
@endsection
