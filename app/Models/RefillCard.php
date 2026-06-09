<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class RefillCard extends Model
{
    protected $table = 'rm_refill_cards';
    protected $primaryKey = 'pin';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $fillable = [
        'pin', 'series', 'password', 'status', 'gross_value', 'generated_on',
        'activated_by', 'activated_on', 'valid_till', 'servicename',
        'dl_limit', 'ul_limit', 'total_limit', 'online_time_limit',
        'expiration', 'available_time',
    ];

    protected $casts = [
        'gross_value' => 'decimal:2',
    ];

    public function cardSeries()
    {
        return $this->belongsTo(CardSeries::class, 'series', 'series');
    }
}
