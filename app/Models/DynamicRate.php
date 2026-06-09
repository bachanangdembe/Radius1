<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DynamicRate extends Model
{
    protected $table = 'rm_dynamic_rates';

    protected $fillable = [
        'day_of_week', 'start_time', 'end_time',
        'dl_rate', 'ul_rate',
        'burst_dl', 'burst_ul',
        'burst_threshold_dl', 'burst_threshold_ul',
        'burst_time_dl', 'burst_time_ul',
        'priority',
    ];
}
