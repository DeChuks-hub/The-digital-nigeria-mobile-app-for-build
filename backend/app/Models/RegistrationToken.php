<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RegistrationToken extends Model
{
    use HasFactory;

    protected $fillable = [
        'token',
        'tier',
        'used_by',
        'used_at',
        'expires_at',
        'is_active',
    ];

    protected $casts = [
        'used_at' => 'datetime',
        'expires_at' => 'datetime',
        'is_active' => 'boolean',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'used_by');
    }

    public function markAsUsed($userId)
    {
        $this->used_by = $userId;
        $this->used_at = now();
        $this->is_active = false;
        $this->save();
    }

    public function isValid()
    {
        if (!$this->is_active) {
            return false;
        }

        if ($this->used_by !== null) {
            return false;
        }

        if ($this->expires_at && $this->expires_at->isPast()) {
            return false;
        }

        return true;
    }
}
