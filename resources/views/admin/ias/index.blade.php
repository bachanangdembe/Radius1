@extends('admin.layouts.app')
@section('title', 'IAS Templates')
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">IAS Templates</h4>
    <a href="{{ route('admin.ias.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> New Template</a>
</div>
<div class="card mb-4">
    <div class="card-body">
        <form method="GET" action="{{ route('admin.ias.index') }}" class="row g-3">
            <div class="col-md-4">
                <input type="text" name="search" class="form-control" placeholder="Search by name or service..." value="{{ request('search') }}">
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100"><i class="bi bi-search"></i> Search</button>
                <a href="{{ route('admin.ias.index') }}" class="btn btn-outline-secondary w-100"><i class="bi bi-x-lg"></i></a>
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
                        <th>Name</th>
                        <th>Price</th>
                        <th>Service</th>
                        <th>Status</th>
                        <th>Expiration</th>
                        <th>DL Limit</th>
                        <th>UL Limit</th>
                        <th>Total Limit</th>
                        <th>Online Time Limit</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($templates as $tpl)
                        <tr>
                            <td><strong>{{ $tpl->iasname }}</strong></td>
                            <td>{{ number_format($tpl->price, 2) }}</td>
                            <td>{{ $tpl->servicename ?? '-' }}</td>
                            <td>
                                @if($tpl->enable)
                                    <span class="badge badge-success">Enabled</span>
                                @else
                                    <span class="badge badge-danger">Disabled</span>
                                @endif
                            </td>
                            <td>{{ $tpl->expiration_date ?? '-' }}</td>
                            <td>{{ $tpl->dl_limit ?? 'Unlimited' }}</td>
                            <td>{{ $tpl->ul_limit ?? 'Unlimited' }}</td>
                            <td>{{ $tpl->total_limit ?? 'Unlimited' }}</td>
                            <td>{{ $tpl->online_time_limit ?? 'Unlimited' }}</td>
                            <td>
                                <a href="{{ route('admin.ias.show', $tpl->iasname) }}" class="btn btn-sm btn-outline-secondary" title="View"><i class="bi bi-eye"></i></a>
                                <a href="{{ route('admin.ias.edit', $tpl->iasname) }}" class="btn btn-sm btn-outline-primary" title="Edit"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.ias.destroy', $tpl->iasname) }}" class="d-inline" onsubmit="return confirm('Delete template {{ $tpl->iasname }}?')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="Delete"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="10" class="text-center text-muted py-4">No IAS templates found.</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($templates, 'links'))
        <div class="card-footer">
            {{ $templates->links() }}
        </div>
    @endif
</div>
@endsection
