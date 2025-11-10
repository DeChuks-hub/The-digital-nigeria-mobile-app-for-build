<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RegistrationTier extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'price',
        'currency',
        'benefits',
        'description',
        'is_active',
        'max_capacity',
        'current_count',
    ];

    protected $casts = [
        'benefits' => 'array',
        'price' => 'decimal:2',
        'is_active' => 'boolean',
    ];

    public function incrementCount()
    {
        $this->increment('current_count');
    }

    public function isFull()
    {
        if ($this->max_capacity === null) {
            return false;
        }
        return $this->current_count >= $this->max_capacity;
    }
}
