<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SpecialAccounting extends Model
{
    protected $table = 'rm_special_accounting';
    protected $fillable = [
        'day_of_week',
        'start_time',
        'end_time',
        'time_ratio',
        'dl_ratio',
        'ul_ratio',
        'connection_allowed',
    ];

    protected $casts = [
        'time_ratio' => 'decimal:2',
        'dl_ratio' => 'decimal:2',
        'ul_ratio' => 'decimal:2',
    ];

    public static $days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
}
