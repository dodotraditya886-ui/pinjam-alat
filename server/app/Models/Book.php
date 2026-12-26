<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
class Book extends Model {
    protected $fillable = ['judul','penulis','tahun','kategori','dipinjam','sinopsis'];
    protected $casts = ['dipinjam' => 'boolean', 'tahun' => 'integer'];
}
