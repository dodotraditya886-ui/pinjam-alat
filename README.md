# Pinjam Alat
Aplikasi peminjaman alat kampus: Flutter (Android dan web), Laravel REST API, MySQL, Sanctum.

## Fitur
- Mahasiswa: daftar, masuk, cari alat, ajukan pinjaman, pantau status, kembalikan lebih awal
- Admin: kelola alat, setujui atau tolak pinjaman, terima pengembalian, unduh CSV

## Ketentuan
Maksimal 7 hari, 2 pinjaman aktif per NIM, denda Rp5.000 per hari.

## Menjalankan server (PHP 8.3+, MySQL)
1. Buat database db_rakbuku
2. cd server, lalu composer install
3. Salin .env.example menjadi .env, atur DB_CONNECTION=mysql dan DB_DATABASE=db_rakbuku
4. php artisan key:generate
5. php artisan migrate --seed
6. php artisan db:seed --class=AlatSeeder
7. php artisan serve --host=0.0.0.0

## Menjalankan aplikasi
cd aplikasi, flutter pub get, flutter run
Di HP, isi alamat server dengan http://IP-LAPTOP:8000 (satu Wi-Fi).

## Web
/pinjam.html, /admin-pinjam.html, /admin.html

Akun admin contoh (khusus latihan): admin@test.com / rahasia123
