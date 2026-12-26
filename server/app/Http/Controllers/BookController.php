<?php
namespace App\Http\Controllers;
use App\Models\Book;
use Illuminate\Http\Request;
class BookController extends Controller {
    private function data(Request $r): array {
        return $r->validate([
            'judul' => 'required|string|max:255', 'penulis' => 'required|string|max:255',
            'tahun' => 'required|integer|between:1000,2100', 'kategori' => 'required|string|max:50',
            'dipinjam' => 'boolean', 'sinopsis' => 'nullable|string|max:2000',
        ]);
    }
    public function index() { return Book::latest('id')->get(); }
    public function store(Request $r) { return response()->json(Book::create($this->data($r)), 201); }
    public function show(Book $book) { return $book; }
    public function update(Request $r, Book $book) { $book->update($this->data($r)); return $book; }
    public function destroy(Book $book) { $book->delete(); return response()->noContent(); }
}
