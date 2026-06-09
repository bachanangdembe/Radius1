@extends('admin.layouts.app')
@section('title', 'Profile')
@section('content')
<div class="row g-4">
    <div class="col-md-8">
        <div class="card h-100">
            <div class="card-header d-flex align-items-center gap-2">
                <i class="bi bi-person-circle fs-5"></i> Profile Details
                <a href="{{ route('admin.manager-portal.profile') }}" class="btn btn-sm btn-outline-primary ms-auto"><i class="bi bi-pencil"></i> Edit</a>
            </div>
            <div class="card-body">
                <table class="table table-sm">
                    <tr><th style="width:120px">Username</th><td>{{ $manager->managername }}</td></tr>
                    <tr><th>Name</th><td>{{ $manager->firstname }} {{ $manager->lastname }}</td></tr>
                    <tr><th>Email</th><td>{{ $manager->email ?? '-' }}</td></tr>
                    <tr><th>Phone</th><td>{{ $manager->phone ?? '-' }}</td></tr>
                    <tr><th>Mobile</th><td>{{ $manager->mobile ?? '-' }}</td></tr>
                    <tr><th>Company</th><td>{{ $manager->company ?? '-' }}</td></tr>
                    <tr><th>Address</th><td>{{ $manager->address ?? '-' }}</td></tr>
                    <tr><th>City / State</th><td>{{ $manager->city ?? '-' }} / {{ $manager->state ?? '-' }}</td></tr>
                    <tr><th>ZIP / Country</th><td>{{ $manager->zip ?? '-' }} / {{ $manager->country ?? '-' }}</td></tr>
                    <tr><th>VAT ID</th><td>{{ $manager->vatid ?? '-' }}</td></tr>
                    <tr><th>Language</th><td>{{ $manager->language ?? 'English' }}</td></tr>
                </table>
            </div>
        </div>
    </div>
    @if(!auth('manager')->user()->list_services)
    <div class="col-md-4">
        <div class="card h-100">
            <div class="card-body text-center d-flex flex-column justify-content-center">
                <span class="text-muted small text-uppercase">Current Balance</span>
                <h2 class="fw-bold mt-2 mb-0">${{ number_format($manager->balance, 2) }}</h2>
                <span class="text-muted small">{{ $manager->managername }}</span>
            </div>
        </div>
    </div>
    @endif
</div>
@endsection
