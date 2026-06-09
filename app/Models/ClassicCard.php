<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ClassicCard extends Model
{
    protected $table = 'rm_classic_cards';
    protected $primaryKey = 'pin';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $fillable = [
        'pin', 'password', 'status', 'gross_value', 'generated_on',
        'activated_by', 'activated_on', 'valid_till', 'servicename',
        'dl_limit', 'ul_limit', 'total_limit', 'online_time_limit',
        'expiration', 'available_time',
    ];
    protected $casts = [
        'gross_value' => 'decimal:2',
    ];
}
