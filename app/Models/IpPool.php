<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class IpPool extends Model
{
    protected $table = 'rm_ippools';
    protected $primaryKey = 'poolname';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $guarded = [];
}
