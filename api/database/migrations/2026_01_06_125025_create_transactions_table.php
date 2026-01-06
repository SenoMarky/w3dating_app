<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('transactions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->string('order_id')->unique(); // mid-{timestamp}-{userId}
            $table->integer('amount'); // dalam rupiah
            $table->string('payment_type')->nullable(); // credit_card, bank_transfer, etc
            $table->enum('status', ['pending', 'settlement', 'expire', 'cancel', 'deny'])->default('pending');
            $table->text('snap_token')->nullable();
            $table->text('payment_details')->nullable(); // JSON response dari Midtrans
            $table->string('product_type'); // plus, gold, platinum
            $table->integer('duration_days')->default(30);
            $table->timestamps();
            
            $table->index(['user_id', 'status']);
            $table->index('order_id');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('transactions');
    }
};
