<?php

namespace App\Http\Controllers;

use App\Models\Dosen;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;


class DosenController extends Controller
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
                'NIDN' => 'required|string|max:50|unique:dosens,NIDN',
                'status' => 'required|string|max:50',
            ]);

            // Check if profile already exists for user
            $existingProfile = Dosen::where('user_id', Auth::id())->first();
            if ($existingProfile) {
                return response()->json([
                    'success' => false,
                    'message' => 'Profile already exists for this user'
                ], 400);
            }

            // Add user_id from authenticated user
            $validated['user_id'] = Auth::id();
            $validated['jumlah_saldo'] = 0;

            $dosen = Dosen::create($validated);

            return response()->json([
                'success' => true,
                'message' => 'Data dosen berhasil disimpan',
                'data' => $dosen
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
    public function show(Dosen $dosen)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Dosen $dosen)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Dosen $dosen)
    {
        // Validate user owns this record
        if ($dosen->user_id !== Auth::id()) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized access'
            ], 403);
        }

        try {
            $validated = $request->validate([
                'nama' => 'required|string|max:255',
                'NIDN' => 'required|string|max:50|unique:dosens,NIDN,' . $dosen->id,
                'status' => 'required|string|max:50',
            ]);

            $dosen->update($validated);

            return response()->json([
                'success' => true,
                'message' => 'Data dosen berhasil diperbarui',
                'data' => $dosen
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Dosen $dosen)
    {
        //
    }

    public function showByUserId($user_id)
    {
        $dosen = Dosen::where('user_id', $user_id)->first();

        if (!$dosen) {
            return response()->json([
                'success' => false,
                'message' => 'Data dosen tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $dosen
        ]);
    }
}
