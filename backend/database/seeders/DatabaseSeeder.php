<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\RegistrationTier;
use App\Models\RegistrationToken;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Seed Registration Tiers
        RegistrationTier::create([
            'name' => 'VIP',
            'price' => 500000.00,
            'currency' => 'NGN',
            'description' => 'Exclusive VIP access with premium benefits',
            'benefits' => [
                'Premium networking lounge access',
                'VIP seating at all sessions',
                'Exclusive dinner with speakers',
                'Priority Q&A sessions',
                'Premium event merchandise',
                'One-on-one meetups with speakers'
            ],
            'is_active' => true,
            'max_capacity' => 100,
        ]);

        RegistrationTier::create([
            'name' => 'Delegate',
            'price' => 150000.00,
            'currency' => 'NGN',
            'description' => 'Full conference access for professionals',
            'benefits' => [
                'Access to all sessions',
                'Networking opportunities',
                'Conference materials',
                'Lunch and refreshments',
                'Event certificate'
            ],
            'is_active' => true,
            'max_capacity' => 500,
        ]);

        RegistrationTier::create([
            'name' => 'Visitor',
            'price' => 10000.00,
            'currency' => 'NGN',
            'description' => 'Basic access to exhibition and select sessions',
            'benefits' => [
                'Exhibition hall access',
                'Select session attendance',
                'Networking zone access',
                'Event program'
            ],
            'is_active' => true,
            'max_capacity' => 2000,
        ]);

        // Seed some sample registration tokens
        $this->createTokens('VIP', 10);
        $this->createTokens('Delegate', 50);
        $this->createTokens('Visitor', 100);
    }

    private function createTokens($tier, $count)
    {
        for ($i = 0; $i < $count; $i++) {
            RegistrationToken::create([
                'token' => 'DN2025-' . strtoupper(Str::random(10)),
                'tier' => $tier,
                'expires_at' => now()->addMonths(6),
                'is_active' => true,
            ]);
        }
    }
}
