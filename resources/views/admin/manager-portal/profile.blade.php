@extends('admin.layouts.app')
@section('title', 'My Profile')
@section('content')
<div class="card">
    <div class="card-header">Edit Profile</div>
    <div class="card-body">
        <form method="POST" action="{{ route('admin.manager-portal.profile') }}" enctype="multipart/form-data">
            @csrf
            <div class="row g-3">
                <div class="col-md-12 text-center mb-3">
                    @if($manager->photo)
                        <img src="{{ asset('storage/' . $manager->photo) }}" alt="Photo" class="rounded-circle" style="width:80px;height:80px;object-fit:cover;border:2px solid var(--theme)">
                    @else
                        <span class="rounded-circle d-inline-flex align-items-center justify-content-center" style="width:80px;height:80px;background:var(--theme);color:#fff;font-size:1.5rem;font-weight:600">{{ strtoupper(substr($manager->firstname ?: $manager->managername, 0, 1)) }}</span>
                    @endif
                    <div class="mt-2">
                        <input type="file" name="photo" class="form-control form-control-sm d-inline-block w-auto" accept="image/*">
                    </div>
                </div>
                <div class="col-md-6">
                    <label class="form-label">Username</label>
                    <input type="text" class="form-control" value="{{ $manager->managername }}" disabled>
                </div>
                <div class="col-md-6">
                    <label class="form-label">Email</label>
                    <input type="email" name="email" class="form-control" value="{{ old('email', $manager->email) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">First Name</label>
                    <input type="text" name="firstname" class="form-control" value="{{ old('firstname', $manager->firstname) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">Last Name</label>
                    <input type="text" name="lastname" class="form-control" value="{{ old('lastname', $manager->lastname) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">Phone</label>
                    <input type="text" name="phone" class="form-control" value="{{ old('phone', $manager->phone) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">Mobile</label>
                    <input type="text" name="mobile" class="form-control" value="{{ old('mobile', $manager->mobile) }}">
                </div>
                <div class="col-12">
                    <label class="form-label">Address</label>
                    <textarea name="address" class="form-control" rows="2">{{ old('address', $manager->address) }}</textarea>
                </div>
                <div class="col-md-6">
                    <label class="form-label">City</label>
                    <input type="text" name="city" class="form-control" value="{{ old('city', $manager->city) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">Company</label>
                    <input type="text" name="company" class="form-control" value="{{ old('company', $manager->company) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">ZIP</label>
                    <input type="text" name="zip" class="form-control" value="{{ old('zip', $manager->zip) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">Country</label>
                    <input type="text" name="country" class="form-control" value="{{ old('country', $manager->country) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">VAT ID</label>
                    <input type="text" name="vatid" class="form-control" value="{{ old('vatid', $manager->vatid) }}">
                </div>
            </div>
            <button type="submit" class="btn btn-primary mt-3"><i class="bi bi-save"></i> Update Profile</button>
        </form>
    </div>
</div>
@endsection
