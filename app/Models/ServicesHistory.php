<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ServicesHistory extends Model
{
    protected $table = 'rm_services_history';
    protected $fillable = [
        'username', 'srvname', 'from_date', 'to_date',
        'total_dl', 'total_ul', 'online_time',
        'net_price', 'vat', 'price',
    ];
    protected $casts = [
        'net_price' => 'decimal:2',
        'vat' => 'decimal:2',
        'price' => 'decimal:2',
        'from_date' => 'datetime',
        'to_date' => 'datetime',
    ];
}
