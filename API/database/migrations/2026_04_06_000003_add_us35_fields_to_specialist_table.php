<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * US 3.5 — Salon Owner: Add Staff Details, App Access & Compensation
     * Adds compensation model, PIN-based login, and status fields to specialist table.
     */
    public function up(): void
    {
        Schema::table('specialist', function (Blueprint $table) {
            $table->string('mobile', 20)->nullable()->after('last_name')
                ->comment('Mobile number for PIN-based login verification');
            $table->enum('compensation_type', ['commission', 'salary'])->default('commission')->after('mobile')
                ->comment('Determines earning model: commission-based or fixed salary');
            $table->decimal('commission_rate', 5, 2)->default(0.00)->after('compensation_type')
                ->comment('Commission percentage (0–100); used when compensation_type = commission');
            $table->decimal('fixed_salary', 10, 2)->default(0.00)->after('commission_rate')
                ->comment('Monthly salary amount for reference; used when compensation_type = salary');
            $table->enum('salary_cycle', ['weekly', 'biweekly', 'monthly'])->nullable()->after('fixed_salary')
                ->comment('Payroll cycle reference for fixed-salary staff');
            $table->string('login_pin', 255)->nullable()->after('salary_cycle')
                ->comment('Hashed 6-digit PIN for staff app login');
            $table->timestamp('pin_reset_at')->nullable()->after('login_pin')
                ->comment('Timestamp of last PIN reset');
            $table->tinyInteger('is_active')->default(1)->after('pin_reset_at')
                ->comment('0 = deactivated (blocks login); 1 = active');
            $table->text('notes')->nullable()->after('is_active')
                ->comment('Internal owner notes about this staff member');
        });
    }

    public function down(): void
    {
        Schema::table('specialist', function (Blueprint $table) {
            $table->dropColumn([
                'mobile',
                'compensation_type',
                'commission_rate',
                'fixed_salary',
                'salary_cycle',
                'login_pin',
                'pin_reset_at',
                'is_active',
                'notes',
            ]);
        });
    }
};
