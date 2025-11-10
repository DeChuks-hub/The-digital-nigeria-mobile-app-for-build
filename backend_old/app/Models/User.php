<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Tymon\JWTAuth\Contracts\JWTSubject;

class User extends Authenticatable implements JWTSubject
{
    use HasFactory, Notifiable;

    protected $fillable = [
        'full_name',
        'email',
        'password',
        'tier',
        'registration_token',
        'qr_code',
        'phone',
        'company',
        'job_title',
        'status',
        'payment_verified',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $casts = [
        'email_verified_at' => 'datetime',
        'payment_verified' => 'boolean',
        'password' => 'hashed',
    ];

    // JWT Methods
    public function getJWTIdentifier()
    {
        return $this->getKey();
    }

    public function getJWTCustomClaims()
    {
        return [];
    }

    // Relationships
    public function payments()
    {
        return $this->hasMany(Payment::class);
    }

    public function registrationToken()
    {
        return $this->hasOne(RegistrationToken::class, 'used_by');
    }

    // Helpers
    public function generateQRCode()
    {
        $this->qr_code = 'DN2025-' . strtoupper(substr(md5($this->email . time()), 0, 10));
        $this->save();
        return $this->qr_code;
    }

    public function activateAccount()
    {
        $this->status = 'active';
        $this->payment_verified = true;
        $this->save();
    }
}
