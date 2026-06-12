<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Invoice extends Model
{
    protected $table = 'rm_invoices';
    protected $guarded = [];
    protected $casts = [
        'paid' => 'boolean',
        'price_net' => 'decimal:2',
        'price_gross' => 'decimal:2',
        'vat' => 'decimal:2',
        'vat_percent' => 'decimal:2',
        'balance' => 'decimal:2',
        'inv_date' => 'datetime',
        'payment_completed_on' => 'datetime',
        'new_expiration' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'username', 'username');
    }

    public function manager()
    {
        return $this->belongsTo(Manager::class, 'managername', 'managername');
    }
}
