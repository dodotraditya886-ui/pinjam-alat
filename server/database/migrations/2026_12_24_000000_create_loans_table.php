<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('loans', function (Blueprint $t) {
            $t->id();
            $t->foreignId('book_id')->constrained()->cascadeOnDelete();
            $t->string('kode', 10)->unique();
            $t->string('nama', 100); $t->string('nim', 30)->index(); $t->string('telepon', 20); $t->string('keperluan');
            $t->date('mulai'); $t->date('kembali');
            $t->string('status', 10)->default('menunggu');
            $t->date('dikembalikan')->nullable();
            $t->unsignedInteger('denda')->default(0);
            $t->string('catatan')->nullable();
            $t->timestamps();
        });
    }
    public function down(): void { Schema::dropIfExists('loans'); }
};
