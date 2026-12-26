<?php
use App\Http\Controllers\{AuthController, BookController, LoanController};
use App\Http\Middleware\Admin;
use Illuminate\Support\Facades\Route;
Route::middleware('throttle:10,1')->group(function () {
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/masuk', [AuthController::class, 'masuk']);
    Route::post('/daftar', [AuthController::class, 'daftar']);
});
Route::get('/foto/{book}', function (App\Models\Book $book) {
    $f = public_path('foto/'.Illuminate\Support\Str::slug($book->judul).'.jpg');
    abort_unless(is_file($f), 404);
    return response()->file($f);
});
Route::middleware('throttle:60,1')->group(function () {
    Route::get('/katalog', [BookController::class, 'index']);
    Route::post('/cek', [LoanController::class, 'cek']);
});
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::post('/pinjam', [LoanController::class, 'store']);
    Route::get('/riwayat', [LoanController::class, 'riwayat']);
    Route::post('/kembalikan/{kode}', [LoanController::class, 'kembalikan']);
    Route::middleware(Admin::class)->group(function () {
        Route::apiResource('books', BookController::class);
        Route::get('/loans', [LoanController::class, 'index']);
        Route::post('/loans/{loan}/{aksi}', [LoanController::class, 'proses'])->whereIn('aksi', ['setuju', 'tolak', 'kembali']);
    });
});
