<?php
namespace App\Http\Middleware;
use Closure;
use Illuminate\Http\Request;
class Admin {
    public function handle(Request $r, Closure $next) {
        abort_unless($r->user()?->peran === 'admin', 403, 'Khusus admin.');
        return $next($r);
    }
}
