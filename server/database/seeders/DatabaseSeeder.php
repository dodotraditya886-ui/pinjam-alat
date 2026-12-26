<?php
namespace Database\Seeders;
use App\Models\{Book, User};
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
class DatabaseSeeder extends Seeder {
    public function run(): void {
        User::firstOrCreate(['email' => 'admin@test.com'], ['name' => 'Admin', 'password' => Hash::make('rahasia123')]);
        User::where('email', 'admin@test.com')->update(['peran' => 'admin']);
        foreach ([['Kamera DSLR 200D','Canon',2022,'Kamera'], ['Proyektor EB-X06','Epson',2023,'Proyektor'],
                  ['Mikrofon Wireless','Boya',2024,'Audio'], ['Laptop ThinkPad','Lenovo',2021,'Komputer'],
                  ['Bor Listrik','Bosch',2020,'Perkakas']] as [$j,$p,$t,$k]) {
            Book::firstOrCreate(['judul' => $j], ['penulis' => $p, 'tahun' => $t, 'kategori' => $k]);
        }
    }
}
