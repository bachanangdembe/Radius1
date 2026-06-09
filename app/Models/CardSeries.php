<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CardSeries extends Model
{
    protected $table = 'rm_card_series';
    protected $primaryKey = 'series';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $fillable = [
        'series', 'cardtype', 'quantity', 'gross_value', 'valid_till', 'generated_on',
        'servicename', 'dl_limit', 'ul_limit', 'total_limit', 'online_time_limit',
        'expiration_type', 'available_time', 'pin_length', 'password_length',
        'simuse', 'prefix', 'groupname', 'sms_verify',
    ];

    protected $casts = [
        'gross_value' => 'decimal:2',
        'sms_verify' => 'boolean',
    ];

    public function refillCards()
    {
        return $this->hasMany(RefillCard::class, 'series', 'series');
    }
}
