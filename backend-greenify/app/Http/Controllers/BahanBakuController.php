<?php

namespace App\Http\Controllers;

use App\Models\BahanBaku;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;

class BahanBakuController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(): JsonResponse
    {
        try {
            $bahanBakus = BahanBaku::orderBy('nama_bahan', 'asc')->get();
            
            return response()->json([
                'success' => true,
                'message' => 'Data bahan baku berhasil diambil',
                'data' => $bahanBakus
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal mengambil data bahan baku: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request): JsonResponse
    {
        try {
            $validatedData = $request->validate([
                'nama_bahan' => 'required|string|max:255',
                'jumlah_bahan' => 'required|string|max:255',
                'satuan' => 'required|string|max:50',
                'kalori' => 'nullable|numeric|min:0|max:9999.99',
                'protein' => 'nullable|numeric|min:0|max:9999.99',
                'karbohidrat' => 'nullable|numeric|min:0|max:9999.99',
                'lemak' => 'nullable|numeric|min:0|max:9999.99',
                'jejak_karbon' => 'required|numeric|min:0|max:999999.99'
            ]);

            $bahanBaku = BahanBaku::create($validatedData);

            return response()->json([
                'success' => true,
                'message' => 'Bahan baku berhasil ditambahkan',
                'data' => $bahanBaku
            ], 201);

        } catch (ValidationException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menambahkan bahan baku',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id): JsonResponse
    {
        try {
            $bahanBaku = BahanBaku::findOrFail($id);

            return response()->json([
                'success' => true,
                'message' => 'Detail bahan baku berhasil diambil',
                'data' => $bahanBaku
            ], 200);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Bahan baku tidak ditemukan',
                'error' => $e->getMessage()
            ], 404);
        }
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id): JsonResponse
    {
        try {
            $bahanBaku = BahanBaku::findOrFail($id);

            $validatedData = $request->validate([
                'nama_bahan' => 'required|string|max:255',
                'jumlah_bahan' => 'required|string|max:255',
                'satuan' => 'required|string|max:50',
                'kalori' => 'nullable|numeric|min:0|max:9999.99',
                'protein' => 'nullable|numeric|min:0|max:9999.99',
                'karbohidrat' => 'nullable|numeric|min:0|max:9999.99',
                'lemak' => 'nullable|numeric|min:0|max:9999.99',
                'jejak_karbon' => 'required|numeric|min:0|max:999999.99'
            ]);

            $bahanBaku->update($validatedData);

            return response()->json([
                'success' => true,
                'message' => 'Bahan baku berhasil diperbarui',
                'data' => $bahanBaku->fresh()
            ], 200);

        } catch (ValidationException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal memperbarui bahan baku',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id): JsonResponse
    {
        try {
            $bahanBaku = BahanBaku::findOrFail($id);
            $nama = $bahanBaku->nama_bahan;
            $bahanBaku->delete();

            return response()->json([
                'success' => true,
                'message' => "Bahan baku '{$nama}' berhasil dihapus"
            ], 200);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menghapus bahan baku',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Search bahan baku by name
     */
    public function search(Request $request): JsonResponse
    {
        try {
            $query = $request->input('q', '');
            
            $bahanBakus = BahanBaku::where('nama_bahan', 'LIKE', "%{$query}%")
                ->orderBy('nama_bahan', 'asc')
                ->get();

            return response()->json([
                'success' => true,
                'message' => 'Hasil pencarian bahan baku',
                'data' => $bahanBakus
            ], 200);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal melakukan pencarian',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}