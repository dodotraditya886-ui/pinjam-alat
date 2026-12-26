<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('books', function (Blueprint $t) {
            $t->id();
            $t->string('judul');
            $t->string('penulis');
            $t->unsignedSmallInteger('tahun');
            $t->string('kategori', 50);
            $t->boolean('dipinjam')->default(false);
            $t->text('sinopsis')->nullable();
            $t->timestamps();
        });
    }
    public function down(): void { Schema::dropIfExists('books'); }
};
