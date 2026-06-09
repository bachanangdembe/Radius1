<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Cmts extends Model
{
    protected $table = 'rm_cmts';
    protected $primaryKey = 'cmtsname';
    public $incrementing = false;
    protected $keyType = 'string';
    protected $guarded = [];
}
