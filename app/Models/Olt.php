<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Olt extends Model
{
    protected $table = 'rm_olts';

    protected $fillable = [
        'name', 'ip', 'port', 'vendor', 'model',
        'snmp_community', 'snmp_version',
        'username', 'password', 'ssh_port',
        'location', 'description', 'enable',
    ];

    protected $casts = [
        'enable' => 'boolean',
        'port' => 'integer',
        'ssh_port' => 'integer',
    ];

    protected $hidden = ['password'];
}
