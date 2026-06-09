# FreeRADIUS Configuration for RadiusManager

## Overview

The RadiusManager Laravel application automatically syncs user data to the
standard FreeRADIUS tables (`radcheck`, `radreply`, `radusergroup`) via
Laravel Observers whenever a user is created, updated, or deleted.

This means you can use the standard FreeRADIUS SQL queries (no custom
dialup.conf needed) for authentication and authorization.

## Files

| File | Purpose |
|---|---|
| `sql.conf` | Main SQL module config (connection, pool, includes) |
| `sql/radiusmanager-dialup.conf` | Custom SQL queries for auth/acct |

## Installation on Linux (apt-based)

```bash
# Install FreeRADIUS and MySQL module
apt install freeradius freeradius-mysql

# Copy config files
cp sql.conf /etc/freeradius/3.0/mods-enabled/sql
cp sql/radiusmanager-dialup.conf /etc/freeradius/3.0/mods-config/sql/

# Configure database credentials in sql.conf
nano /etc/freeradius/3.0/mods-enabled/sql

# Set password for MySQL root (or create a dedicated user)
mysql -u root -e "CREATE USER 'radius'@'localhost' IDENTIFIED BY 'password';"
mysql -u root -e "GRANT ALL ON radius.* TO 'radius'@'localhost';"

# Restart FreeRADIUS
systemctl restart freeradius
```

## Installation on Windows

FreeRADIUS on Windows is experimental. Consider using a Linux VM or
WSL (Windows Subsystem for Linux) for production.

## Testing

```bash
# Test authentication
radtest testuser testpass localhost 0 testing123

# Check live logs
tail -f /var/log/freeradius/radius.log
```

## How Sync Works

1. User created in Laravel admin → `UserObserver::created()` fires
2. `RadiusSyncService::syncUser()` writes to:
   - `radcheck`: `Cleartext-Password`, `Auth-Type`
   - `radreply`: `Mikrotik-Rate-Limit`, `Session-Timeout`, IP attributes
   - `radusergroup`: group membership
3. FreeRADIUS authenticates against `radcheck` + `radreply` using standard queries

## RadiusManager Cleanup

Run this artisan command periodically to remove stale RADIUS entries:

```bash
php artisan radius:cleanup
```
