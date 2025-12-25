<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            // Make phone_number nullable
            $table->string('phone_number', 20)->nullable()->change();
            // Make country_code nullable (remove default)
            $table->string('country_code', 5)->nullable()->change();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            // Revert to original
            $table->string('phone_number', 20)->change();
            $table->string('country_code', 5)->default('+61')->change();
        });
    }
};
