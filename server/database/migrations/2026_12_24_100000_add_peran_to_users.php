<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\{DB, Schema};
return new class extends Migration {
    public function up(): void {
        Schema::table('users', function (Blueprint $t) {
            $t->string('nim', 15)->nullable()->unique();
            $t->string('peran', 10)->default('mahasiswa');
        });
        DB::table('users')->where('email', 'admin@test.com')->update(['peran' => 'admin']);
    }
    public function down(): void { Schema::table('users', fn (Blueprint $t) => $t->dropColumn(['nim', 'peran'])); }
};
