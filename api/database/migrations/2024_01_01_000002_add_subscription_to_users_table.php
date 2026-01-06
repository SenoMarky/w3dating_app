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
        Schema::table('users', function (Blueprint $table) {
            $table->string('subscription_type')->nullable()->after('last_active_at'); // plus, gold, platinum
            $table->dateTime('subscription_expires_at')->nullable()->after('subscription_type');
            $table->boolean('is_premium')->default(false)->after('subscription_expires_at');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('subscription_type');
            $table->dropColumn('subscription_expires_at');
            $table->dropColumn('is_premium');
        });
    }
};
