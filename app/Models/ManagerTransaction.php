<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ManagerTransaction extends Model
{
    protected $table = 'manager_transactions';
    protected $guarded = [];
    protected $casts = [
        'amount' => 'decimal:2',
        'transaction_date' => 'datetime',
        'processed_date' => 'datetime',
    ];

    public function manager()
    {
        return $this->belongsTo(Manager::class, 'managername', 'managername');
    }
}
