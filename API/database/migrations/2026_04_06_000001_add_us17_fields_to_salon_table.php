<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * US 1.7 — Salon Owner: Signup Process & Shop Image Upload
     * Adds signup tracking fields to the salon table.
     */
    public function up(): void
    {
        Schema::table('salon', function (Blueprint $table) {
            $table->tinyInteger('signup_step')->default(1)->after('verified')
                ->comment('Last completed signup step (1–8)');
            $table->tinyInteger('profile_complete')->default(0)->after('signup_step')
                ->comment('1 = all mandatory signup steps completed');
            $table->text('verification_note')->nullable()->after('profile_complete')
                ->comment('Admin rejection reason shown to owner');
        });
    }

    public function down(): void
    {
        Schema::table('salon', function (Blueprint $table) {
            $table->dropColumn(['signup_step', 'profile_complete', 'verification_note']);
        });
    }
};
