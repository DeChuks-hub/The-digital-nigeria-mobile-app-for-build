<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('full_name');
            $table->string('email')->unique();
            $table->timestamp('email_verified_at')->nullable();
            $table->string('password');
            $table->enum('tier', ['VIP', 'Delegate', 'Visitor'])->nullable();
            $table->string('registration_token')->nullable()->unique();
            $table->string('qr_code')->nullable()->unique();
            $table->string('phone')->nullable();
            $table->string('company')->nullable();
            $table->string('job_title')->nullable();
            $table->enum('status', ['pending', 'active', 'suspended'])->default('pending');
            $table->boolean('payment_verified')->default(false);
            $table->rememberToken();
            $table->timestamps();
            
            $table->index('email');
            $table->index('qr_code');
            $table->index('registration_token');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('users');
    }
};
