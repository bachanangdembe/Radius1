<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Nas extends Model
{
    protected $table = 'rm_nas';
    protected $primaryKey = 'nasname';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $guarded = [];
    protected $casts = [
        'enable_mtik_api' => 'boolean',
    ];
}
