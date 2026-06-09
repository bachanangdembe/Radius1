<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class IasTemplate extends Model
{
    protected $table = 'rm_ias_templates';
    protected $primaryKey = 'iasname';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $casts = [
        'enable' => 'boolean',
        'price' => 'decimal:2',
    ];
}
