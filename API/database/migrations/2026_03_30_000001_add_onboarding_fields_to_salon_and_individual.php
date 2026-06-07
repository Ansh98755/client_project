<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * Run the migrations.
     * Adds service_radius and lunch_break fields required for Epic 1 onboarding:
     *  - service_radius (US 1.2): max km a provider will travel for home service
     *  - lunch_break    (US 1.3): JSON {start, end, is_enabled} global daily break
     */
    public function up(): void
    {
        Schema::table('salon', function (Blueprint $table) {
            $table->double('service_radius', 8, 2)->default(0)->after('service_at_home')
                ->comment('Max travel radius in km for home service (US 1.2)');
            $table->text('lunch_break')->nullable()->after('timing')
                ->comment('JSON: {start, end, is_enabled} global lunch break (US 1.3)');
        });

        Schema::table('individual', function (Blueprint $table) {
            $table->double('service_radius', 8, 2)->default(0)->after('in_home')
                ->comment('Max travel radius in km for home service (US 1.2)');
            $table->text('lunch_break')->nullable()->after('timing')
                ->comment('JSON: {start, end, is_enabled} global lunch break (US 1.3)');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('salon', function (Blueprint $table) {
            $table->dropColumn(['service_radius', 'lunch_break']);
        });

        Schema::table('individual', function (Blueprint $table) {
            $table->dropColumn(['service_radius', 'lunch_break']);
        });
    }
};
