<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;

class User extends Authenticatable
{
    protected $table = 'rm_users';
    protected $primaryKey = 'username';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $fillable = [
        'username', 'password', 'firstname', 'lastname', 'company', 'email', 'phone', 'mobile',
        'address', 'city', 'zip', 'country', 'state', 'vatid', 'comment',
        'language', 'invoice_alert', 'email_alert', 'sms_alert',
        'edit_ucp_profile', 'edit_ucp_password',
        'geolocation', 'total_limit', 'dl_limit', 'ul_limit', 'online_time_limit',
        'dl_rate', 'ul_rate', 'simuse',
        'enableuser', 'acctype', 'owner', 'createdon', 'deposit', 'service', 'groupname', 'expiration', 'graced_at',
        'mac', 'static_ip', 'ippool', 'ip_mode',
    ];

    public function setPasswordAttribute($value)
    {
        if ($value && !preg_match('/^[0-9a-f]{32}$/i', $value)) {
            $this->attributes['password'] = md5($value);
        } else {
            $this->attributes['password'] = $value;
        }
    }

    protected $casts = [
        'enableuser' => 'boolean',
        'verified' => 'boolean',
        'invoice_alert' => 'boolean',
        'email_alert' => 'boolean',
        'sms_alert' => 'boolean',
        'edit_ucp_profile' => 'boolean',
        'edit_ucp_password' => 'boolean',
        'deposit' => 'decimal:2',
        'acctype' => 'integer',
        'simuse' => 'integer',
        'expiration' => 'datetime',
        'graced_at' => 'datetime',
        'createdon' => 'datetime',
        'contract_valid_till' => 'datetime',
    ];

    public function manager()
    {
        return $this->belongsTo(Manager::class, 'owner', 'managername');
    }

    public function servicePlan()
    {
        return $this->belongsTo(Service::class, 'service', 'srvname');
    }

    public function userGroup()
    {
        return $this->belongsTo(UserGroup::class, 'groupname', 'groupname');
    }

    public function invoices()
    {
        return $this->hasMany(Invoice::class, 'username', 'username');
    }

    public function radaccts()
    {
        return $this->hasMany(Radacct::class, 'username', 'username');
    }
}
