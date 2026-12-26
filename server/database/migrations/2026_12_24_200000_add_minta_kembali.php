<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void { Schema::table('loans', fn (Blueprint $t) => $t->date('minta_kembali')->nullable()); }
    public function down(): void { Schema::table('loans', fn (Blueprint $t) => $t->dropColumn('minta_kembali')); }
};
