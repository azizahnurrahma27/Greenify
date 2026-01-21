<?php

namespace App\Http\Controllers;

use App\Models\MenuHarian;
use Illuminate\Http\Request;

class MenuHarianController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $query = MenuHarian::with('menuMakanan')
            ->where('tanggal', now()->toDateString());
        if (!request()->has('all_status')) {
            $query->where('status', 'tersedia');
        }
        $menus = $query->orderBy('tanggal', 'desc')->get();
        return response()->json($menus);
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
            'menu_makanan_id' => 'required|exists:menu_makanans,id',
            'tanggal' => 'required|date',
            'kuota_tersedia' => 'required|integer',
            'sisa_stok' => 'required|integer',
            'status' => 'required|string',
            'waktu_mulai_jual' => 'nullable',
            'waktu_selesai_jual' => 'nullable'
        ]);
        $menu = MenuHarian::create($validated);
        return response()->json($menu, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(MenuHarian $menuHarian)
    {
        $menuHarian->load('menuMakanan');
        return response()->json($menuHarian);
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(MenuHarian $menuHarian)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, MenuHarian $menuHarian)
    {
        $validated = $request->validate([
            'menu_makanan_id' => 'sometimes|exists:menu_makanans,id',
            'tanggal' => 'sometimes|date',
            'kuota_tersedia' => 'sometimes|integer',
            'sisa_stok' => 'sometimes|integer',
            'status' => 'sometimes|string',
            'waktu_mulai_jual' => 'nullable',
            'waktu_selesai_jual' => 'nullable'
        ]);

        // If status is being set to 'tidak_dijual', set waktu_selesai_jual
        if (isset($validated['status']) && $validated['status'] === 'tidak_dijual') {
            $validated['waktu_selesai_jual'] = now()->format('H:i:s');
        }
        $menuHarian->update($validated);
        return response()->json($menuHarian);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(MenuHarian $menuHarian)
    {
        $menuHarian->delete();
        return response()->json(['message' => 'Deleted']);
    }
}
