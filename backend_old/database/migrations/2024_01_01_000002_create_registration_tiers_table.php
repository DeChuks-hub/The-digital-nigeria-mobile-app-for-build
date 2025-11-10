<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('registration_tiers', function (Blueprint $table) {
            $table->id();
            $table->string('name'); // VIP, Delegate, Visitor
            $table->decimal('price', 10, 2);
            $table->string('currency')->default('NGN');
            $table->json('benefits')->nullable();
            $table->text('description')->nullable();
            $table->boolean('is_active')->default(true);
            $table->integer('max_capacity')->nullable();
            $table->integer('current_count')->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('registration_tiers');
    }
};
