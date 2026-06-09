@extends('admin.layouts.app')
@section('title', __('messages.special_accounting'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.special_accounting') }}</h4>
    <a href="{{ route('admin.special-accounting.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_rule') }}</a>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.day') }}</th>
                        <th>{{ __('messages.start_time') }}</th>
                        <th>{{ __('messages.end_time') }}</th>
                        <th>{{ __('messages.time_ratio') }}</th>
                        <th>{{ __('messages.dl_ratio') }}</th>
                        <th>{{ __('messages.ul_ratio') }}</th>
                        <th>{{ __('messages.connection') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($records as $r)
                        <tr>
                            <td><strong>{{ \App\Models\SpecialAccounting::$days[$r->day_of_week] }}</strong></td>
                            <td>{{ $r->start_time }}</td>
                            <td>{{ $r->end_time }}</td>
                            <td>{{ $r->time_ratio }}</td>
                            <td>{{ $r->dl_ratio }}</td>
                            <td>{{ $r->ul_ratio }}</td>
                            <td>
                                @if($r->connection_allowed === 'yes')
                                    <span class="badge badge-success">{{ __('messages.allowed') }}</span>
                                @else
                                    <span class="badge badge-danger">{{ __('messages.blocked') }}</span>
                                @endif
                            </td>
                            <td>
                                <a href="{{ route('admin.special-accounting.edit', $r->id) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.special-accounting.destroy', $r->id) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_rule_confirm') }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="8" class="text-center text-muted py-4">{{ __('messages.no_special_accounting_rules_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($records, 'links'))
        <div class="card-footer">
            {{ $records->links() }}
        </div>
    @endif
</div>
@endsection
