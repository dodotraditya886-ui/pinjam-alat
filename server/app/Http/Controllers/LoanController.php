<?php
namespace App\Http\Controllers;
use App\Models\{Book, Loan};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
class LoanController extends Controller {
    public function store(Request $r) {
        $u = $r->user();
        abort_unless($u->peran === 'mahasiswa' && $u->nim, 403, 'Hanya akun mahasiswa yang bisa meminjam.');
        $hari = Loan::hariIni();
        $batas = date('Y-m-d', strtotime("$hari +14 days"));
        $d = $r->validate([
            'book_id' => 'required|exists:books,id', 'telepon' => ['required', 'regex:/^[0-9+]{9,15}$/'],
            'keperluan' => 'required|string|min:10|max:255',
            'mulai' => "required|date_format:Y-m-d|after_or_equal:$hari|before_or_equal:$batas",
            'kembali' => 'required|date_format:Y-m-d|after_or_equal:mulai', 'setuju' => 'accepted',
        ]);
        abort_if((strtotime($d['kembali']) - strtotime($d['mulai'])) / 86400 > 7, 422, 'Lama pinjam maksimal 7 hari.');
        unset($d['setuju']);
        $d += ['nama' => $u->name, 'nim' => $u->nim];
        return DB::transaction(function () use ($d, $hari) {
            $alat = Book::lockForUpdate()->findOrFail($d['book_id']);
            $aktif = ['menunggu', 'dipinjam'];
            abort_if($alat->dipinjam || Loan::where('book_id', $alat->id)->whereIn('status', $aktif)->exists(), 422, 'Alat sedang dipinjam atau sudah diajukan orang lain.');
            abort_if(Loan::where('nim', $d['nim'])->where('status', 'dipinjam')->where('kembali', '<', $hari)->exists(), 422, 'Kembalikan dulu alat yang terlambat.');
            abort_if(Loan::where('nim', $d['nim'])->whereIn('status', $aktif)->count() >= 2, 422, 'Maksimal 2 peminjaman aktif per NIM.');
            $l = Loan::create($d + ['kode' => Str::upper(Str::random(8))]);
            return response()->json(['kode' => $l->kode], 201);
        });
    }
    public function cek(Request $r) {
        $d = $r->validate(['kode' => 'required', 'nim' => 'required']);
        $l = Loan::with('book')->where('kode', Str::upper($d['kode']))->where('nim', $d['nim'])->first();
        abort_unless($l, 404, 'Data tidak ditemukan. Cek kode dan NIM.');
        return $this->ringkas($l);
    }
    public function kembalikan(Request $r, string $kode) {
        $l = Loan::where('kode', $kode)->where('nim', $r->user()->nim)->where('status', 'dipinjam')->firstOrFail();
        $l->update(['minta_kembali' => Loan::hariIni()]);
        return response()->noContent();
    }
    public function riwayat(Request $r) {
        return Loan::with('book')->where('nim', $r->user()->nim)->latest('id')->get()->map(fn ($l) => $this->ringkas($l));
    }
    private function ringkas(Loan $l): array {
        return ['kode' => $l->kode, 'alat' => $l->book->judul, 'status' => $l->status, 'kembali' => $l->kembali, 'terlambat' => $l->terlambat,
            'denda' => $l->status === 'selesai' ? $l->denda : $l->terlambat * Loan::DENDA, 'catatan' => $l->catatan, 'minta_kembali' => $l->minta_kembali];
    }
    public function index() { return Loan::with('book')->latest('id')->get(); }
    public function proses(Request $r, Loan $loan, string $aksi) {
        $r->validate(['catatan' => 'nullable|string|max:255']);
        $asal = $aksi === 'kembali' ? 'dipinjam' : 'menunggu';
        return DB::transaction(function () use ($r, $loan, $aksi, $asal) {
            $l = Loan::lockForUpdate()->findOrFail($loan->id);
            abort_unless($l->status === $asal, 422, 'Status pengajuan sudah berubah.');
            if ($aksi === 'kembali') {
                $l->dikembalikan = Loan::hariIni();
                $l->status = 'selesai';
                $l->denda = $l->terlambat * Loan::DENDA;
            } else {
                $l->status = $aksi === 'setuju' ? 'dipinjam' : 'ditolak';
            }
            $l->catatan = $r->catatan;
            $l->save();
            if ($aksi !== 'tolak') $l->book->update(['dipinjam' => $aksi === 'setuju']);
            return $l;
        });
    }
}
