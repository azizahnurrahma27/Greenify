<?php

namespace App\Http\Controllers;

use App\Models\Mahasiswa;
use App\Http\Requests\StoreMahasiswaRequest;
use App\Http\Requests\UpdateMahasiswaRequest;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class MahasiswaController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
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
        try {
            $validated = $request->validate([
                'nama' => 'required|string|max:255',
                'npm' => 'required|string|max:50|unique:mahasiswas,npm',
                'program_studi_id' => 'required|integer|exists:program_studis,id', // Changed validation
                'status' => 'required|string|max:50',
            ]);

            // Check if profile already exists for user
            $existingProfile = Mahasiswa::where('user_id', Auth::id())->first();
            if ($existingProfile) {
                return response()->json([
                    'success' => false,
                    'message' => 'Profile already exists for this user'
                ], 400);
            }

            // Add user_id from authenticated user
            $validated['user_id'] = Auth::id();
            $validated['jumlah_pesanan'] = 0;
            $validated['jumlah_saldo'] = 0;

            $mahasiswa = Mahasiswa::create($validated);

            return response()->json([
                'success' => true,
                'message' => 'Data mahasiswa berhasil disimpan',
                'data' => $mahasiswa
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Mahasiswa $mahasiswa)
    {
        //
    }

    /**
     * Get mahasiswa by user_id.
     */
    public function showByUserId($user_id)
    {
        try {
            \Log::info('Fetching mahasiswa profile for user_id: ' . $user_id);
            
            $mahasiswa = Mahasiswa::with([
                'user:id,name,email',
                'programStudi:id,nama'
            ])->where('user_id', $user_id)->first();

            if (!$mahasiswa) {
                \Log::info('Mahasiswa not found for user_id: ' . $user_id);
                return response()->json([
                    'success' => false,
                    'message' => 'Data mahasiswa tidak ditemukan'
                ], 404);
            }

            $mahasiswaData = $mahasiswa->toArray();
            
            // Ensure all fields have default values
            $mahasiswaData['total_koin'] = $mahasiswaData['total_koin'] ?? 0;
            $mahasiswaData['jumlah_jejak_karbon'] = $mahasiswaData['jumlah_jejak_karbon'] ?? 0;
            $mahasiswaData['jumlah_saldo'] = $mahasiswaData['jumlah_saldo'] ?? 0;
            $mahasiswaData['jumlah_pesanan'] = $mahasiswaData['jumlah_pesanan'] ?? 0;

            return response()->json([
                'success' => true,
                'data' => $mahasiswaData
            ]);
            
        } catch (\Exception $e) {
            \Log::error('Error in showByUserId: ' . $e->getMessage());
            return response()->json([
                'success' => false,
                'message' => 'Internal server error',
                'debug_message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Mahasiswa $mahasiswa)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Mahasiswa $mahasiswa)
    {
        // Check if the user owns this record
        if ($mahasiswa->user_id !== Auth::id()) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized access'
            ], 403);
        }

        $validated = $request->validate([
            'nama' => 'required|string|max:255',
            'npm' => 'required|string|max:50|unique:mahasiswas,npm,' . $mahasiswa->id,
            'program_studi_id' => 'required|integer|min:1|max:3',
        ]);

        $mahasiswa->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Data mahasiswa berhasil diperbarui',
            'data' => $mahasiswa
        ]);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Mahasiswa $mahasiswa)
    {
        //
    }

    /**
     * Get top customers based on jumlah_pesanan.
     */
    public function getTopCustomers()
    {
        try {
            $topCustomers = Mahasiswa::with(['user', 'programStudi'])
                ->orderByDesc('jumlah_pesanan')
                ->take(5)
                ->get();

            return response()->json([
                'success' => true,
                'data' => $topCustomers
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to get top customers: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Update the coin balance for the authenticated user.
     */
    public function updateCoin()
    {
        try {
            \Log::info('Updating coin for user: ' . Auth::id());
            
            $mahasiswa = Mahasiswa::where('user_id', Auth::id())->first();
            
            if (!$mahasiswa) {
                \Log::error('Mahasiswa profile not found for user: ' . Auth::id());
                return response()->json([
                    'success' => false,
                    'message' => 'Mahasiswa profile not found'
                ], 404);
            }

            // Increment total_koin
            $mahasiswa->increment('total_koin');
            
            \Log::info('Coin updated successfully. New total: ' . $mahasiswa->total_koin);

            return response()->json([
                'success' => true,
                'message' => 'Coin updated successfully',
                'data' => [
                    'total_koin' => $mahasiswa->total_koin
                ]
            ]);
        } catch (\Exception $e) {
            \Log::error('Error updating coin: ' . $e->getMessage());
            return response()->json([
                'success' => false,
                'message' => 'Error updating coin: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Spin to pick a random winner from top customers and reset jumlah_pesanan.
     */
    public function spinWinner()
    {
        try {
            // Ambil top 5 customers
            $topCustomers = Mahasiswa::with(['user', 'programStudi'])
                ->orderByDesc('jumlah_pesanan')
                ->take(5)
                ->get();

            if ($topCustomers->isEmpty()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Tidak ada customer untuk di-spin'
                ], 404);
            }

            // Pilih satu pemenang secara acak
            $winner = $topCustomers->random();

            // Reset jumlah_pesanan semua mahasiswa ke 0
            Mahasiswa::query()->update(['jumlah_pesanan' => 0]);

            return response()->json([
                'success' => true,
                'message' => 'Pemenang berhasil di-spin dan jumlah_pesanan direset',
                'winner' => $winner
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Spin gagal: ' . $e->getMessage()
            ], 500);
        }
    }
}