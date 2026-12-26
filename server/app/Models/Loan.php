<?php
namespace App\Models;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\Model;
class Loan extends Model {
    const DENDA = 5000;
    protected $guarded = [];
    protected $appends = ['terlambat'];
    public static function hariIni(): string { return now('Asia/Jakarta')->toDateString(); }
    public function book() { return $this->belongsTo(Book::class); }
    public function getTerlambatAttribute(): int {
        $akhir = $this->dikembalikan ?? self::hariIni();
        if (!in_array($this->status, ['dipinjam', 'selesai']) || $akhir <= $this->kembali) return 0;
        return (int) Carbon::parse($this->kembali)->diffInDays(Carbon::parse($akhir));
    }
}
