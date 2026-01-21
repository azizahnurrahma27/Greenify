<?php

namespace App\Http\Controllers;

use App\Models\KomposisiMakanan;
use Illuminate\Http\Request;

class KomposisiMakananController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $query = KomposisiMakanan::with(['menuMakanan', 'bahanBaku']);
        if (request()->has('menu_makanan_id')) {
            $query->where('menu_makanan_id', request('menu_makanan_id'));
        }
        $data = $query->get();

        // Tambahkan mapping URL foto dan hitung total nutrisi
        $data = $data->map(function ($item) {
            if ($item->menuMakanan) {
                $item->menuMakanan->foto_url = url('api/menu-makanan/' . $item->menuMakanan->id . '/image');
            }
            // Hitung total nutrisi jika bahan baku tersedia dan jumlah_bahan > 0
            if ($item->bahanBaku && $item->jumlah_bahan > 0 && $item->bahanBaku->jumlah_bahan > 0) {
                $factor = $item->jumlah_bahan / $item->bahanBaku->jumlah_bahan;
                $item->total_protein = round($factor * $item->bahanBaku->protein, 2);
                $item->total_karbohidrat = round($factor * $item->bahanBaku->karbohidrat, 2);
                $item->total_lemak = round($factor * $item->bahanBaku->lemak, 2);
                $item->total_jejak_karbon = round($factor * $item->bahanBaku->jejak_karbon, 2);
            } else {
                $item->total_protein = null;
                $item->total_karbohidrat = null;
                $item->total_lemak = null;
                $item->total_jejak_karbon = null;
            }
            return $item;
        });

        // Hitung total keseluruhan
        $total = [
            'protein' => $data->sum('total_protein'),
            'karbohidrat' => $data->sum('total_karbohidrat'),
            'lemak' => $data->sum('total_lemak'),
            'jejak_karbon' => $data->sum('total_jejak_karbon'),
        ];

        return response()->json([
            'data' => $data,
            'total' => $total,
        ]);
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
            'bahan_baku_id' => 'required|exists:bahan_bakus,id',
            'jumlah_bahan' => 'required|numeric',
            'satuan' => 'required|string',
        ]);
        $komposisi = KomposisiMakanan::create($validated);

        // Update total nutrisi menu makanan
        $this->updateMenuMakananTotals($validated['menu_makanan_id']);

        return response()->json($komposisi, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $komposisi = KomposisiMakanan::with(['menuMakanan', 'bahanBaku'])->findOrFail($id);
        return response()->json($komposisi);
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(KomposisiMakanan $komposisiMakanan)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $komposisi = KomposisiMakanan::findOrFail($id);
        $validated = $request->validate([
            'menu_makanan_id' => 'sometimes|exists:menu_makanans,id',
            'bahan_baku_id' => 'sometimes|exists:bahan_bakus,id',
            'jumlah_bahan' => 'sometimes|numeric',
            'satuan' => 'sometimes|string',
        ]);
        $komposisi->update($validated);

        // Update total nutrisi menu makanan
        $menuMakananId = $validated['menu_makanan_id'] ?? $komposisi->menu_makanan_id;
        $this->updateMenuMakananTotals($menuMakananId);

        return response()->json($komposisi);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        $komposisi = KomposisiMakanan::findOrFail($id);
        $menuMakananId = $komposisi->menu_makanan_id;
        $komposisi->delete();

        // Update total nutrisi menu makanan
        $this->updateMenuMakananTotals($menuMakananId);

        return response()->json(['message' => 'Deleted successfully']);
    }

    /**
     * Hitung dan update jumlah nutrisi pada menu_makanans.
     */
    private function updateMenuMakananTotals($menuMakananId)
    {
        $komposisis = \App\Models\KomposisiMakanan::with('bahanBaku')
            ->where('menu_makanan_id', $menuMakananId)
            ->get();

        $jumlahProtein = 0;
        $jumlahKarbohidrat = 0;
        $jumlahLemak = 0;
        $jumlahJejakKarbon = 0;

        foreach ($komposisis as $item) {
            if ($item->bahanBaku && $item->jumlah_bahan > 0 && $item->bahanBaku->jumlah_bahan > 0) {
                $factor = $item->jumlah_bahan / $item->bahanBaku->jumlah_bahan;
                $jumlahProtein += $factor * $item->bahanBaku->protein;
                $jumlahKarbohidrat += $factor * $item->bahanBaku->karbohidrat;
                $jumlahLemak += $factor * $item->bahanBaku->lemak;
                $jumlahJejakKarbon += $factor * $item->bahanBaku->jejak_karbon;
            }
        }

        \App\Models\MenuMakanan::where('id', $menuMakananId)->update([
            'jumlah_protein' => round($jumlahProtein, 2),
            'jumlah_karbohidrat' => round($jumlahKarbohidrat, 2),
            'jumlah_lemak' => round($jumlahLemak, 2),
            'jumlah_jejak_karbon' => round($jumlahJejakKarbon, 2),
        ]);
    }

    // Opsional: Endpoint untuk rekap semua menu (bisa dipanggil manual jika perlu)
    public function rekapTotalSemuaMenu()
    {
        $menuIds = \App\Models\MenuMakanan::pluck('id');
        foreach ($menuIds as $id) {
            $this->updateMenuMakananTotals($id);
        }
        return response()->json(['message' => 'Rekap total semua menu selesai']);
    }
}
