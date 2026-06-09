@extends('admin.layouts.app')
@section('title', 'Edit OLT')
@section('content')
<div class="card">
    <div class="card-header"><i class="bi bi-pencil me-2"></i>Edit OLT: {{ $olt->name }}</div>
    <div class="card-body">
        <form method="POST" action="{{ route('admin.olts.update', $olt) }}">
            @csrf @method('PUT')
            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label required">Name</label>
                    <input type="text" name="name" class="form-control" value="{{ old('name', $olt->name) }}" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label required">Vendor</label>
                    <select name="vendor" class="form-select" required>
                        <option value="vsol" @selected(old('vendor',$olt->vendor)=='vsol')>VSOL</option>
                        <option value="bdcom" @selected(old('vendor',$olt->vendor)=='bdcom')>BDCOM</option>
                        <option value="hsgq" @selected(old('vendor',$olt->vendor)=='hsgq')>HSGQ</option>
                        <option value="huawei" @selected(old('vendor',$olt->vendor)=='huawei')>Huawei</option>
                    </select>
                </div>
                <div class="col-md-6">
                    <label class="form-label required">IP Address</label>
                    <input type="text" name="ip" class="form-control" value="{{ old('ip', $olt->ip) }}" required>
                </div>
                <div class="col-md-3">
                    <label class="form-label">SNMP Port</label>
                    <input type="number" name="port" class="form-control" value="{{ old('port', $olt->port) }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">SNMP Version</label>
                    <select name="snmp_version" class="form-select">
                        <option value="v2c" @selected(old('snmp_version',$olt->snmp_version)=='v2c')>v2c</option>
                        <option value="v1" @selected(old('snmp_version')=='v1')>v1</option>
                        <option value="v3" @selected(old('snmp_version')=='v3')>v3</option>
                    </select>
                </div>
                <div class="col-md-6">
                    <label class="form-label">SNMP Community</label>
                    <input type="text" name="snmp_community" class="form-control" value="{{ old('snmp_community', $olt->snmp_community) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">Model</label>
                    <input type="text" name="model" class="form-control" value="{{ old('model', $olt->model) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">SSH Username</label>
                    <input type="text" name="username" class="form-control" value="{{ old('username', $olt->username) }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">SSH Password</label>
                    <input type="password" name="password" class="form-control" placeholder="Leave blank to keep">
                </div>
                <div class="col-md-4">
                    <label class="form-label">SSH Port</label>
                    <input type="number" name="ssh_port" class="form-control" value="{{ old('ssh_port', $olt->ssh_port) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">Location</label>
                    <input type="text" name="location" class="form-control" value="{{ old('location', $olt->location) }}">
                </div>
                <div class="col-md-6">
                    <label class="form-label">Description</label>
                    <input type="text" name="description" class="form-control" value="{{ old('description', $olt->description) }}">
                </div>
                <div class="col-12">
                    <div class="form-check">
                        <input type="checkbox" name="enable" class="form-check-input" value="1" @checked(old('enable',$olt->enable))>
                        <label class="form-check-label">Enabled</label>
                    </div>
                </div>
            </div>
            <button type="submit" class="btn btn-primary mt-3"><i class="bi bi-save"></i> Update</button>
        </form>
    </div>
</div>
@endsection
