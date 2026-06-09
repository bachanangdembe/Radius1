<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class BankSetting extends Model
{
    protected $table = 'bank_settings';

    protected $fillable = [
        'bank_name',
        'account_name',
        'account_number',
        'branch',
    ];
}
