<?php
namespace App\Http\Controllers;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
class AuthController extends Controller {
    private function sesi(User $u) { return ['token' => $u->createToken('app')->plainTextToken, 'nama' => $u->name, 'nim' => $u->nim]; }
    private function cocok(Request $r, string $peran): User {
        $r->validate(['email' => 'required|email', 'password' => 'required']);
        $u = User::where('email', $r->email)->first();
        abort_unless($u && $u->peran === $peran && Hash::check($r->password, $u->password), 401, 'Email atau password salah');
        return $u;
    }
    public function login(Request $r) { return $this->sesi($this->cocok($r, 'admin')); }
    public function masuk(Request $r) { return $this->sesi($this->cocok($r, 'mahasiswa')); }
    public function daftar(Request $r) {
        $d = $r->validate(['nama' => 'required|string|max:100', 'nim' => 'required|digits_between:8,15|unique:users,nim',
            'email' => 'required|email|unique:users,email', 'password' => 'required|min:8']);
        $u = new User;
        $u->forceFill(['name' => $d['nama'], 'nim' => $d['nim'], 'email' => $d['email'], 'password' => Hash::make($d['password']), 'peran' => 'mahasiswa'])->save();
        return response()->json($this->sesi($u), 201);
    }
    public function logout(Request $r) { $r->user()->currentAccessToken()->delete(); return response()->noContent(); }
}
