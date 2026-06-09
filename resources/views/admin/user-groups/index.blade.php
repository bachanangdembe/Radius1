@extends('admin.layouts.app')
@section('title', __('messages.user_groups'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.user_groups') }}</h4>
    @if(auth('manager')->user()->list_services)
    <a href="{{ route('admin.user-groups.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> {{ __('messages.new_user_group') }}</a>
    @endif
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>{{ __('messages.group_name') }}</th>
                        <th>{{ __('messages.description') }}</th>
                        <th>{{ __('messages.actions') }}</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($userGroups as $userGroup)
                        <tr>
                            <td><strong>{{ $userGroup->groupname }}</strong></td>
                            <td>{{ $userGroup->description ?? '-' }}</td>
                            <td>
                                <a href="{{ route('admin.user-groups.show', $userGroup->groupname) }}" class="btn btn-sm btn-outline-info" title="{{ __('messages.view') }}"><i class="bi bi-eye"></i></a>
                                @if(auth('manager')->user()->list_services)
                                <a href="{{ route('admin.user-groups.edit', $userGroup->groupname) }}" class="btn btn-sm btn-outline-primary" title="{{ __('messages.edit') }}"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.user-groups.destroy', $userGroup->groupname) }}" class="d-inline" onsubmit="return confirm('{{ __('messages.delete_user_group_confirm', ['name' => $userGroup->groupname]) }}')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="{{ __('messages.delete') }}"><i class="bi bi-trash"></i></button>
                                </form>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="3" class="text-center text-muted py-4">{{ __('messages.no_user_groups_found') }}</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($userGroups, 'links'))
        <div class="card-footer">
            {{ $userGroups->links() }}
        </div>
    @endif
</div>
@endsection
