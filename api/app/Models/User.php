<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'email',
        'password',
        'phone_number',
        'country_code',
        'is_active',
        'last_active_at',
        'subscription_type',
        'subscription_expires_at',
        'is_premium',
    ];

    protected $hidden = [
        'password',
    ];

    protected $casts = [
        'last_active_at' => 'datetime',
        'is_active' => 'boolean',
        'subscription_expires_at' => 'datetime',
        'is_premium' => 'boolean',
    ];

    public function profile()
    {
        return $this->hasOne(UserProfile::class);
    }

    public function photos()
    {
        return $this->hasMany(UserPhoto::class);
    }

    public function interests()
    {
        return $this->belongsToMany(Interest::class, 'user_interests');
    }

    public function filter()
    {
        return $this->hasOne(UserFilter::class);
    }

    public function subscription()
    {
        return $this->hasOne(Subscription::class);
    }

    public function swipesGiven()
    {
        return $this->hasMany(Swipe::class, 'user_id');
    }

    public function swipesReceived()
    {
        return $this->hasMany(Swipe::class, 'target_user_id');
    }

    public function matches()
    {
        return $this->belongsToMany(User::class, 'matches', 'user_id', 'matched_user_id')
            ->withTimestamps();
    }

    public function sentMessages()
    {
        return $this->hasMany(Message::class, 'sender_id');
    }

    public function receivedMessages()
    {
        return $this->hasMany(Message::class, 'receiver_id');
    }

    public function hasActiveSubscription()
    {
        return $this->subscription && 
               $this->subscription->status === 'active' &&
               $this->subscription->expires_at > now();
    }

    // Check if user has active premium (dari Midtrans payment)
    public function hasPremium()
    {
        return $this->is_premium && $this->subscription_expires_at && $this->subscription_expires_at > now();
    }

    public function transactions()
    {
        return $this->hasMany(Transaction::class);
    }

    /**
     * Get events created by this user
     */
    public function events()
    {
        return $this->hasMany(Event::class);
    }

    /**
     * Get events this user has joined
     */
    public function joinedEvents()
    {
        return $this->belongsToMany(Event::class, 'event_user')->withTimestamps();
    }
}
