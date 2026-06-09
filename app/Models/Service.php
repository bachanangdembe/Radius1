<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Service extends Model
{
    protected $table = 'rm_services';
    protected $primaryKey = 'srvname';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $guarded = [];
    protected $casts = [
        'enable' => 'boolean',
        'price_net' => 'decimal:2',
        'price_gross' => 'decimal:2',
        'vat' => 'decimal:2',
        'add_mode_auto' => 'boolean',
        'add_mode_manual' => 'boolean',
        'reset_ctr' => 'boolean',
        'ignore_static_ip' => 'boolean',
        'generate_tftp_boot' => 'boolean',
        'advanced_cm_config' => 'boolean',
        'available_ucp' => 'boolean',
        'auto_renew' => 'boolean',
    ];

    public function users()
    {
        return $this->hasMany(User::class, 'service', 'srvname');
    }
}
