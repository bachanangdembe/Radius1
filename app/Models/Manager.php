<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;

class Manager extends Authenticatable
{
    protected $table = 'rm_managers';
    protected $primaryKey = 'managername';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $guarded = [];

    protected $hidden = [
        'password', 'remember_token',
    ];

    protected $casts = [
        'enable' => 'boolean',
        'list_users' => 'boolean',
        'register_users' => 'boolean',
        'edit_users' => 'boolean',
        'delete_users' => 'boolean',
        'access_invoices' => 'boolean',
        'access_all_invoices' => 'boolean',
        'edit_invoices' => 'boolean',
        'allow_negative_balance' => 'boolean',
        'list_managers' => 'boolean',
        'register_managers' => 'boolean',
        'edit_managers' => 'boolean',
        'delete_managers' => 'boolean',
        'list_online_users' => 'boolean',
        'disconnect_users' => 'boolean',
        'billing_functions' => 'boolean',
        'overall_traffic_report' => 'boolean',
        'card_system_ias' => 'boolean',
        'list_services' => 'boolean',
        'register_services' => 'boolean',
        'edit_services' => 'boolean',
        'delete_services' => 'boolean',
        'access_all_users' => 'boolean',
        'allow_discount_prices' => 'boolean',
        'edit_privileged_user_data' => 'boolean',
        'enable_canceling_invoices' => 'boolean',
        'maintain_aps' => 'boolean',
        'connection_report' => 'boolean',
        'accounting_summary' => 'boolean',
        'edit_mac_address' => 'boolean',
        'balance' => 'decimal:2',
    ];

    public function users()
    {
        return $this->hasMany(User::class, 'owner', 'managername');
    }

    public function invoices()
    {
        return $this->hasMany(Invoice::class, 'managername', 'managername');
    }

    public function transactions()
    {
        return $this->hasMany(ManagerTransaction::class, 'managername', 'managername');
    }
}
