@extends('admin.layouts.app')
@section('title', 'OLTs')
@section('content')
<div class="card">
    <div class="card-header d-flex justify-content-between align-items-center">
        <span><i class="bi bi-hdd-stack me-2"></i>OLT Devices</span>
        <a href="{{ route('admin.olts.create') }}" class="btn btn-sm btn-primary"><i class="bi bi-plus-lg"></i> Add OLT</a>
    </div>
    <div class="card-body">
        <form method="GET" class="mb-3">
            <div class="input-group">
                <input type="text" name="search" class="form-control" placeholder="Search by name, IP or vendor..." value="{{ request('search') }}">
                <button class="btn btn-outline-secondary" type="submit"><i class="bi bi-search"></i></button>
            </div>
        </form>
        <div class="table-responsive">
            <table class="table">
                <thead>
                    <tr>
                        <th>Name</th>
                        <th>IP</th>
                        <th>Vendor</th>
                        <th>Model</th>
                        <th>Location</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($olts as $olt)
                    <tr>
                        <td>{{ $olt->name }}</td>
                        <td>{{ $olt->ip }}:{{ $olt->port }}</td>
                        <td><span class="badge bg-info text-white">{{ strtoupper($olt->vendor) }}</span></td>
                        <td>{{ $olt->model ?? '-' }}</td>
                        <td>{{ $olt->location ?? '-' }}</td>
                        <td>{!! $olt->enable ? '<span class="badge badge-success">Enabled</span>' : '<span class="badge badge-danger">Disabled</span>' !!}</td>
                        <td>
                            <a href="{{ route('admin.olts.show', $olt) }}" class="btn btn-sm btn-outline-info" title="Manage"><i class="bi bi-hdd"></i></a>
                            <a href="{{ route('admin.olts.edit', $olt) }}" class="btn btn-sm btn-outline-primary" title="Edit"><i class="bi bi-pencil"></i></a>
                            <form action="{{ route('admin.olts.destroy', $olt) }}" method="POST" class="d-inline" onsubmit="return confirm('Delete this OLT?')">
                                @csrf @method('DELETE')
                                <button class="btn btn-sm btn-outline-danger" title="Delete"><i class="bi bi-trash"></i></button>
                            </form>
                        </td>
                    </tr>
                    @empty
                    <tr><td colspan="7" class="text-center text-muted py-4">No OLT devices found.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
        {{ $olts->links() }}
    </div>
</div>
@endsection
