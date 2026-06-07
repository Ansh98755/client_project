<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * US 2.5 — Category Default Images for Services
     * Adds default_image to categories, cover_is_default to services and packages.
     */
    public function up(): void
    {
        Schema::table('categories', function (Blueprint $table) {
            $table->string('default_image', 255)->nullable()->after('cover')
                ->comment('Admin-curated default image filename for this category');
        });

        Schema::table('services', function (Blueprint $table) {
            $table->tinyInteger('cover_is_default')->default(1)->after('cover')
                ->comment('1 = showing category default image; 0 = owner has uploaded custom image');
        });

        Schema::table('packages', function (Blueprint $table) {
            $table->tinyInteger('cover_is_default')->default(1)->after('cover')
                ->comment('1 = showing primary service default image; 0 = owner has uploaded custom image');
        });
    }

    public function down(): void
    {
        Schema::table('categories', function (Blueprint $table) {
            $table->dropColumn('default_image');
        });

        Schema::table('services', function (Blueprint $table) {
            $table->dropColumn('cover_is_default');
        });

        Schema::table('packages', function (Blueprint $table) {
            $table->dropColumn('cover_is_default');
        });
    }
};
