<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ScheduledService extends Model
{
    protected $table = 'rm_scheduled_services';

    protected $fillable = [
        'username', 'old_service', 'new_service', 'requested_on',
        'requested_by', 'scheduled_to', 'status'
    ];

    protected $casts = [
        'requested_on' => 'datetime',
        'scheduled_to' => 'datetime',
    ];
}
