<?php

namespace App\Http\Controllers;

use App\Models\PemenangSpin;
use App\Models\Mahasiswa;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class PemenangSpinController extends Controller
{
    /**
     * Display the current winner (valid for 7 days).
     */
    public function index()
    {
        // Ambil pemenang spin dalam 7 hari terakhir
        $winner = PemenangSpin::with('mahasiswa.user')
            ->where('created_at', '>=', Carbon::now()->subDays(7))
            ->latest()
            ->first();

        return response()->json([
            'winner' => $winner
        ]);
    }

    /**
     * Store a new winner (only if not already set for the week).
     */
    public function store(Request $request)
    {
        // Cek apakah sudah ada pemenang dalam 7 hari terakhir
        $existing = PemenangSpin::where('created_at', '>=', Carbon::now()->subDays(7))->first();
        if ($existing) {
            return response()->json([
                'message' => 'Sudah ada pemenang spin untuk 7 hari terakhir.',
                'winner' => $existing
            ], 409);
        }

        $request->validate([
            'mahasiswa_id' => 'required|exists:mahasiswas,id'
        ]);

        $winner = PemenangSpin::create([
            'mahasiswa_id' => $request->mahasiswa_id
        ]);

        return response()->json([
            'message' => 'Pemenang spin berhasil disimpan.',
            'winner' => $winner->load('mahasiswa.user')
        ]);
    }

    /**
     * Klaim hadiah pemenang spin.
     */
    public function claim(Request $request, $id)
    {
        $pemenang = PemenangSpin::find($id);
        if (!$pemenang) {
            return response()->json(['message' => 'Pemenang tidak ditemukan.'], 404);
        }
        if ($pemenang->klaim === 'sudah') {
            return response()->json(['message' => 'Hadiah sudah diklaim sebelumnya.'], 409);
        }
        $pemenang->klaim = 'sudah';
        $pemenang->save();

        return response()->json([
            'message' => 'Hadiah berhasil diklaim.',
            'winner' => $pemenang->load('mahasiswa.user')
        ]);
    }
}
