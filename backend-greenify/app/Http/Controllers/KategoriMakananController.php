<?php

namespace App\Http\Controllers;

use App\Models\KategoriMakanan;
use App\Http\Requests\StoreKategoriMakananRequest;
use App\Http\Requests\UpdateKategoriMakananRequest;
use Illuminate\Http\Request;

class KategoriMakananController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        return KategoriMakanan::all();
    }

    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'nama_kategori' => 'required|string|max:255',
        ]);

        return KategoriMakanan::create($validated);
    }

    /**
     * Display the specified resource.
     */
    public function show(KategoriMakanan $kategoriMakanan)
    {
        return $kategoriMakanan;
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(KategoriMakanan $kategoriMakanan)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, KategoriMakanan $kategoriMakanan)
    {
        $validated = $request->validate([
            'nama_kategori' => 'required|string|max:255',
        ]);

        $kategoriMakanan->update($validated);
        return $kategoriMakanan;
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(KategoriMakanan $kategoriMakanan)
    {
        $kategoriMakanan->delete();
        return response()->noContent();
    }

    public function search(Request $request)
    {
        $query = $request->get('q');
        return KategoriMakanan::where('nama_kategori', 'like', "%$query%")->get();
    }
}
