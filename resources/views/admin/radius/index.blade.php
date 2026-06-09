@extends('admin.layouts.app')
@section('title', __('messages.radius_server_config'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.radius_server_configuration') }}</h4>
</div>

<div class="row mb-4">
    <div class="col-md-3">
        <div class="card text-center">
            <div class="card-body">
                <h5 class="card-title text-info">{{ $stats['radcheck_count'] }}</h5>
                <p class="card-text text-muted">{{ __('messages.radcheck_entries') }}</p>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card text-center">
            <div class="card-body">
                <h5 class="card-title text-info">{{ $stats['radreply_count'] }}</h5>
                <p class="card-text text-muted">{{ __('messages.radreply_entries') }}</p>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card text-center">
            <div class="card-body">
                <h5 class="card-title text-success">{{ $stats['active_sessions'] }}</h5>
                <p class="card-text text-muted">{{ __('messages.active_sessions') }}</p>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card text-center">
            <div class="card-body">
                <h5 class="card-title text-secondary">{{ $stats['total_acct'] }}</h5>
                <p class="card-text text-muted">{{ __('messages.total_accounting_records') }}</p>
            </div>
        </div>
    </div>
</div>

<ul class="nav nav-tabs mb-3" id="radiusTabs" role="tablist">
    <li class="nav-item" role="presentation">
        <button class="nav-link active" id="sql-tab" data-bs-toggle="tab" data-bs-target="#sql" type="button" role="tab">sql.conf</button>
    </li>
    <li class="nav-item" role="presentation">
        <button class="nav-link" id="dialup-tab" data-bs-toggle="tab" data-bs-target="#dialup" type="button" role="tab">dialup.conf</button>
    </li>
    <li class="nav-item" role="presentation">
        <button class="nav-link" id="guide-tab" data-bs-toggle="tab" data-bs-target="#guide" type="button" role="tab">{{ __('messages.install_guide') }}</button>
    </li>
</ul>

<div class="tab-content">
    <div class="tab-pane fade show active" id="sql" role="tabpanel">
        <div class="card">
            <div class="card-body p-0">
                <pre class="mb-0 p-3" style="max-height: 500px; overflow-y: auto; background: #1e1e2e; color: #cdd6f4; font-size: 13px;"><code>{{ $sqlConfig }}</code></pre>
            </div>
        </div>
    </div>
    <div class="tab-pane fade" id="dialup" role="tabpanel">
        <div class="card">
            <div class="card-body p-0">
                <pre class="mb-0 p-3" style="max-height: 500px; overflow-y: auto; background: #1e1e2e; color: #cdd6f4; font-size: 13px;"><code>{{ $dialupConfig }}</code></pre>
            </div>
        </div>
    </div>
    <div class="tab-pane fade" id="guide" role="tabpanel">
        <div class="card">
            <div class="card-body">
                <h5>{{ __('messages.install_linux_apt') }}</h5>
                <pre class="p-3" style="background: #1e1e2e; color: #cdd6f4; border-radius: 6px;"><code># Install FreeRADIUS and MySQL module
apt install freeradius freeradius-mysql

# Copy config files
cp {{ resource_path('radius-config/sql.conf') }} /etc/freeradius/3.0/mods-enabled/sql
cp {{ resource_path('radius-config/sql/radiusmanager-dialup.conf') }} /etc/freeradius/3.0/mods-config/sql/

# Configure database credentials in sql.conf
nano /etc/freeradius/3.0/mods-enabled/sql

# Create a dedicated database user
mysql -u root -e "CREATE USER 'radius'@'localhost' IDENTIFIED BY 'password';"
mysql -u root -e "GRANT ALL ON radius.* TO 'radius'@'localhost';"

# Restart FreeRADIUS
systemctl restart freeradius</code></pre>

                <h5 class="mt-3">{{ __('messages.testing') }}</h5>
                <pre class="p-3" style="background: #1e1e2e; color: #cdd6f4; border-radius: 6px;"><code># Test authentication (replace with actual user)
radtest testuser testpass localhost 0 testing123

# Check logs
tail -f /var/log/freeradius/radius.log</code></pre>

                <h5 class="mt-3">{{ __('messages.artisan_command') }}</h5>
                <p>{{ __('messages.radius_cleanup_desc') }}</p>
                <pre class="p-3" style="background: #1e1e2e; color: #cdd6f4; border-radius: 6px;"><code>php artisan radius:cleanup</code></pre>
            </div>
        </div>
    </div>
</div>
@endsection
