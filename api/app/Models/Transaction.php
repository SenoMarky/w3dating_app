<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Transaction extends Model
{
    protected $fillable = [
        'user_id',
        'order_id',
        'amount',
        'payment_type',
        'status',
        'snap_token',
        'payment_details',
        'product_type',
        'duration_days',
    ];

    protected $casts = [
        'payment_details' => 'array',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // Scope untuk mendapatkan transaksi yang settlement
    public function scopeSettled($query)
    {
        return $query->where('status', 'settlement');
    }

    // Scope untuk pending
    public function scopePending($query)
    {
        return $query->where('status', 'pending');
    }
}
