<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * US 3.6 — Salon Owner: Wallet — Online Payments & Platform Commission
     * Adds commission snapshot and wallet credit fields to appointments table.
     */
    public function up(): void
    {
        Schema::table('appointments', function (Blueprint $table) {
            $table->decimal('commission_rate_snapshot', 5, 2)->nullable()->after('grand_total')
                ->comment('Platform commission rate at time of booking — preserved for history');
            $table->decimal('commission_amount', 10, 2)->nullable()->after('commission_rate_snapshot')
                ->comment('Computed platform commission deducted from this booking');
            $table->decimal('net_owner_credit', 10, 2)->nullable()->after('commission_amount')
                ->comment('grand_total − commission_amount; amount credited to owner wallet');
            $table->timestamp('wallet_credited_at')->nullable()->after('net_owner_credit')
                ->comment('When the wallet credit was processed');
        });
    }

    public function down(): void
    {
        Schema::table('appointments', function (Blueprint $table) {
            $table->dropColumn([
                'commission_rate_snapshot',
                'commission_amount',
                'net_owner_credit',
                'wallet_credited_at',
            ]);
        });
    }
};
