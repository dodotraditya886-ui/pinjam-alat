<?php
namespace Database\Seeders;
use App\Models\Book;
use Illuminate\Database\Seeder;
class AlatSeeder extends Seeder {
    public function run(): void {
        foreach (json_decode(file_get_contents(database_path('alat.json')), true) as $a) {
            unset($a['cari']);
            Book::firstOrCreate(['judul' => $a['judul']], $a);
        }
    }
}
