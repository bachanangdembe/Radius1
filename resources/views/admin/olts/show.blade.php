@extends('admin.layouts.app')
@section('title', $olt->name)
@section('content')
<div class="row g-3">
    <div class="col-md-4">
        <div class="card">
            <div class="card-header">OLT Details</div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th>Name</th><td>{{ $olt->name }}</td></tr>
                    <tr><th>IP</th><td>{{ $olt->ip }}:{{ $olt->port }}</td></tr>
                    <tr><th>Vendor</th><td><span class="badge bg-info text-white">{{ strtoupper($olt->vendor) }}</span></td></tr>
                    <tr><th>Model</th><td>{{ $olt->model ?? '-' }}</td></tr>
                    <tr><th>Location</th><td>{{ $olt->location ?? '-' }}</td></tr>
                    <tr><th>Status</th><td>{!! $olt->enable ? '<span class="badge badge-success">Enabled</span>' : '<span class="badge badge-danger">Disabled</span>' !!}</td></tr>
                </table>
                <a href="{{ route('admin.olts.edit', $olt) }}" class="btn btn-sm btn-outline-primary w-100"><i class="bi bi-pencil"></i> Edit</a>
            </div>
        </div>
    </div>
    <div class="col-md-8">
        <div class="card">
            <div class="card-header d-flex justify-content-between align-items-center">
                <span><i class="bi bi-hdd me-2"></i>ONTs / Interfaces</span>
                <button class="btn btn-sm btn-outline-secondary" onclick="location.reload()"><i class="bi bi-arrow-clockwise"></i> Refresh</button>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table mb-0">
                        <thead>
                            <tr>
                                <th>Interface</th>
                                <th>Status / Value</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse($onts as $ont)
                            <tr>
                                <td>{{ $ont['interface'] }}</td>
                                <td><span class="badge bg-secondary">{{ $ont['value'] ?? 'N/A' }}</span></td>
                                <td>
                                    <form action="{{ route('admin.olts.reboot-ont', $olt) }}" method="POST" class="d-inline" onsubmit="return confirm('Reboot ONT {{ $ont['interface'] }}?')">
                                        @csrf
                                        <input type="hidden" name="interface" value="{{ $ont['interface'] }}">
                                        <button class="btn btn-sm btn-outline-warning" title="Reboot"><i class="bi bi-arrow-repeat"></i></button>
                                    </form>
                                </td>
                            </tr>
                            @empty
                            <tr><td colspan="3" class="text-center text-muted py-4">No ONTs found or unable to connect.</td></tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
