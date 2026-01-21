<?php

namespace App\Http\Controllers;

use App\Models\Edukasi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Response;
use Illuminate\Support\Facades\Auth;

class EdukasiController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $edukasi = Edukasi::with('user')->orderBy('created_at', 'desc')->get();

        $edukasi->transform(function ($item) {
            if ($item->foto) {
                $item->foto_url = url("/api/edukasi/{$item->id}/image");
            }
            unset($item->foto);
            return $item;
        });

        return response()->json([
            'success' => true,
            'data' => $edukasi
        ]);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        try {
            $validator = Validator::make($request->all(), [
                'judul' => 'required|string|max:255',
                'isi' => 'required|string',
                'foto' => 'required|string',
                'foto_name' => 'required|string',
                'foto_mime_type' => 'required|string'
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'errors' => $validator->errors()
                ], 422);
            }

            $data = [
                'user_id' => Auth::id(),
                'judul' => $request->judul,
                'isi' => $request->isi,
                'foto' => $request->foto,
                'foto_mime_type' => $request->foto_mime_type,
                'foto_name' => $request->foto_name
            ];

            $edukasi = new Edukasi();
            foreach ($data as $key => $value) {
                $edukasi->$key = $value;
            }
            $edukasi->save();

            if ($edukasi->foto) {
                $edukasi->foto_url = url("/api/edukasi/{$edukasi->id}/image");
            }
            unset($edukasi->foto);

            return response()->json([
                'success' => true,
                'message' => 'Edukasi berhasil dibuat',
                'data' => $edukasi->load('user')
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Edukasi $edukasi)
    {
        if ($edukasi->foto) {
            $edukasi->foto_url = url("/api/edukasi/{$edukasi->id}/image");
        }
        unset($edukasi->foto);

        return response()->json([
            'success' => true,
            'data' => $edukasi->load('user')
        ]);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Edukasi $edukasi)
    {
        try {
            if ($edukasi->user_id !== Auth::id()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized to update this edukasi'
                ], 403);
            }

            $validator = Validator::make($request->all(), [
                'judul' => 'required|string|max:255',
                'isi' => 'required|string',
                'foto' => 'nullable|string',
                'foto_name' => 'required_with:foto|string',
                'foto_mime_type' => 'required_with:foto|string'
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'errors' => $validator->errors()
                ], 422);
            }

            $data = $request->only(['judul', 'isi']);

            if ($request->has('foto')) {
                $data['foto'] = $request->foto;
                $data['foto_mime_type'] = $request->foto_mime_type;
                $data['foto_name'] = $request->foto_name;
            }

            foreach ($data as $key => $value) {
                $edukasi->$key = $value;
            }
            $edukasi->save();

            if ($edukasi->foto) {
                $edukasi->foto_url = url("/api/edukasi/{$edukasi->id}/image");
            }
            unset($edukasi->foto);

            return response()->json([
                'success' => true,
                'message' => 'Edukasi berhasil diupdate',
                'data' => $edukasi->load('user')
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Edukasi $edukasi)
    {
        try {
            if ($edukasi->user_id !== Auth::id()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized to delete this edukasi'
                ], 403);
            }

            $edukasi->delete();

            return response()->json([
                'success' => true,
                'message' => 'Edukasi berhasil dihapus'
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Search for edukasi.
     */
    public function search(Request $request)
    {
        $query = Edukasi::query();

        if ($request->has('search')) {
            $searchTerm = $request->search;
            $query->where('judul', 'LIKE', "%{$searchTerm}%")
                  ->orWhere('isi', 'LIKE', "%{$searchTerm}%");
        }

        $results = $query->with('user')->orderBy('created_at', 'desc')->get();

        $results->transform(function ($item) {
            if ($item->foto) {
                $item->foto_url = url("/api/edukasi/{$item->id}/image");
            }
            unset($item->foto);
            return $item;
        });

        return response()->json([
            'success' => true,
            'data' => $results
        ]);
    }

    /**
     * Serve the image for a specific edukasi.
     */
    public function getImage(Edukasi $edukasi)
    {
        if (!$edukasi->foto) {
            return response()->json(['error' => 'Image not found'], 404);
        }

        $imageData = base64_decode($edukasi->foto);

        return Response::make($imageData, 200, [
            'Content-Type' => $edukasi->foto_mime_type ?? 'image/jpeg',
            'Content-Disposition' => 'inline; filename="' . ($edukasi->foto_name ?? 'image.jpg') . '"',
            'Cache-Control' => 'public, max-age=31536000',
        ]);
    }

    /**
     * Get base64 encoded image for a specific edukasi.
     */
    public function getImageBase64(Edukasi $edukasi)
    {
        if (!$edukasi->foto) {
            return response()->json(['error' => 'Image not found'], 404);
        }

        $mimeType = $edukasi->foto_mime_type ?? 'image/jpeg';

        return response()->json([
            'success' => true,
            'data' => [
                'image_data' => "data:{$mimeType};base64,{$edukasi->foto}",
                'mime_type' => $mimeType,
                'filename' => $edukasi->foto_name ?? 'image.jpg'
            ]
        ]);
    }
}