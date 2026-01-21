<?php

namespace App\Http\Controllers;

use App\Models\MenuMakanan;
use App\Models\KategoriMakanan;
use App\Models\MenuHarian;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Response;

class MenuMakananController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $menuMakanan = MenuMakanan::with('kategoriMakanan')->get();
        
        // Transform data to include base64 image data or image URL
        $menuMakanan->transform(function ($item) {
            if ($item->foto) {
                $item->foto_url = url("/api/menu-makanan/{$item->id}/image");
            }
            // Field nutrisi akan otomatis ikut jika tidak di-hide di model
            unset($item->foto);
            return $item;
        });
        
        return response()->json($menuMakanan);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        try {
            $validator = Validator::make($request->all(), [
                'nama_makanan' => 'required|string|max:255',
                'deskripsi' => 'nullable|string',
                'harga' => 'required|numeric',
                'kategori_makanan_id' => 'nullable|exists:kategori_makanans,id',
                'nama_kategori' => 'required_without:kategori_makanan_id|string|max:255',
                'status_sehat' => 'nullable|in:true,false,0,1',
                'foto' => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
                // Tambahkan validasi jika ingin mengisi manual
                'jumlah_protein' => 'nullable|numeric',
                'jumlah_karbohidrat' => 'nullable|numeric',
                'jumlah_lemak' => 'nullable|numeric',
                'jumlah_jejak_karbon' => 'nullable|numeric',
            ]);

            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }

            // Handle kategori_makanan creation if needed
            if (!$request->kategori_makanan_id && $request->nama_kategori) {
                $kategori = KategoriMakanan::create(['nama_kategori' => $request->nama_kategori]);
                $request->merge(['kategori_makanan_id' => $kategori->id]);
            }

            // Prepare data for insertion
            $data = [
                'nama_makanan' => $request->nama_makanan,
                'deskripsi' => $request->deskripsi,
                'harga' => $request->harga,
                'kategori_makanan_id' => $request->kategori_makanan_id,
                'status_sehat' => $request->has('status_sehat') ? filter_var($request->status_sehat, FILTER_VALIDATE_BOOLEAN) : false,
                // Tambahkan field total_* jika ada di request
                'jumlah_protein' => $request->jumlah_protein,
                'jumlah_karbohidrat' => $request->jumlah_karbohidrat,
                'jumlah_lemak' => $request->jumlah_lemak,
                'jumlah_jejak_karbon' => $request->jumlah_jejak_karbon,
            ];

            // Handle file upload to base64
            if ($request->hasFile('foto')) {
                $file = $request->file('foto');
                if ($file->isValid()) {
                    $imageData = file_get_contents($file->getPathname());
                    $data['foto'] = base64_encode($imageData);
                    $data['foto_mime_type'] = $file->getMimeType();
                    $data['foto_name'] = $file->getClientOriginalName();
                } else {
                    return response()->json(['errors' => ['foto' => ['File gambar tidak valid']]], 422);
                }
            }

            $menuMakanan = MenuMakanan::create($data);

            // Hitung dan update total nutrisi setelah menu dibuat
            $this->updateMenuMakananTotals($menuMakanan->id);

            // Add foto_url for response and remove binary data
            if ($menuMakanan->foto) {
                $menuMakanan->foto_url = url("/api/menu-makanan/{$menuMakanan->id}/image");
            }
            unset($menuMakanan->foto);

            return response()->json($menuMakanan->load('kategoriMakanan'), 201);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(MenuMakanan $menuMakanan)
    {
        // Update total nutrisi sebelum menampilkan detail (optional, agar selalu up-to-date)
        $this->updateMenuMakananTotals($menuMakanan->id);

        if ($menuMakanan->foto) {
            $menuMakanan->foto_url = url("/api/menu-makanan/{$menuMakanan->id}/image");
        }
        // Remove binary data from response
        unset($menuMakanan->foto);
        return response()->json($menuMakanan->load('kategoriMakanan'));
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, MenuMakanan $menuMakanan)
    {
        try {
            $validator = Validator::make($request->all(), [
                'nama_makanan' => 'sometimes|string|max:255',
                'deskripsi' => 'nullable|string',
                'harga' => 'sometimes|numeric',
                'kategori_makanan_id' => 'nullable|exists:kategori_makanans,id',
                'nama_kategori' => 'required_without:kategori_makanan_id|string|max:255',
                'status_sehat' => 'nullable|in:true,false,0,1',
                'foto' => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
                // Tambahkan validasi jika ingin mengisi manual
                'jumlah_protein' => 'nullable|numeric',
                'r' => 'nullable|numeric',
                'jumlah_lemak' => 'nullable|numeric',
                'jumlah_jejak_karbon' => 'nullable|numeric',
            ]);

            if ($validator->fails()) {
                return response()->json(['errors' => $validator->errors()], 422);
            }

            // Handle kategori_makanan creation if needed
            if (!$request->kategori_makanan_id && $request->nama_kategori) {
                $kategori = KategoriMakanan::create(['nama_kategori' => $request->nama_kategori]);
                $request->merge(['kategori_makanan_id' => $kategori->id]);
            }

            $data = $request->only(['nama_makanan', 'deskripsi', 'harga', 'kategori_makanan_id']);
            
            if ($request->has('status_sehat')) {
                $data['status_sehat'] = filter_var($request->status_sehat, FILTER_VALIDATE_BOOLEAN);
            }

            // Tambahkan field total_* jika ada di request
            if ($request->has('jumlah_protein')) $data['jumlah_protein'] = $request->jumlah_protein;
            if ($request->has('jumlah_karbohidrat')) $data['jumlah_karbohidrat'] = $request->jumlah_karbohidrat;
            if ($request->has('jumlah_lemak')) $data['jumlah_lemak'] = $request->jumlah_lemak;
            if ($request->has('jumlah_jejak_karbon')) $data['jumlah_jejak_karbon'] = $request->jumlah_jejak_karbon;

            // Handle file upload to base64
            if ($request->hasFile('foto')) {
                $file = $request->file('foto');
                if ($file->isValid()) {
                    $imageData = file_get_contents($file->getPathname());
                    $data['foto'] = base64_encode($imageData);
                    $data['foto_mime_type'] = $file->getMimeType();
                    $data['foto_name'] = $file->getClientOriginalName();
                } else {
                    return response()->json(['errors' => ['foto' => ['File gambar tidak valid']]], 422);
                }
            }

            $menuMakanan->update($data);

            // Hitung dan update total nutrisi setelah menu diupdate
            $this->updateMenuMakananTotals($menuMakanan->id);
            
            // Add foto_url for response and remove binary data
            if ($menuMakanan->foto) {
                $menuMakanan->foto_url = url("/api/menu-makanan/{$menuMakanan->id}/image");
            }
            unset($menuMakanan->foto);
            
            return response()->json($menuMakanan->load('kategoriMakanan'));
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(MenuMakanan $menuMakanan)
    {
        $menuMakanan->delete();
        return response()->json(null, 204);
    }

    /**
     * Search for a resource.
     */
    public function search(Request $request)
    {
        $query = MenuMakanan::query();

        if ($request->has('search')) {
            $searchTerm = $request->search;
            $query->where('nama_makanan', 'LIKE', "%{$searchTerm}%");
        }

        $results = $query->with('kategoriMakanan')->get();
        
        // Transform data to include image URL and remove binary data
        $results->transform(function ($item) {
            if ($item->foto) {
                $item->foto_url = url("/api/menu-makanan/{$item->id}/image");
            }
            unset($item->foto);
            return $item;
        });

        return response()->json($results);
    }

    /**
     * Serve the image for a specific menu item.
     */
    public function getImage(MenuMakanan $menuMakanan)
    {
        if (!$menuMakanan->foto) {
            return response()->json(['error' => 'Image not found'], 404);
        }

        $imageData = base64_decode($menuMakanan->foto);

        // Debug: cek apakah $imageData valid
        if (!$imageData) {
            return response()->json(['error' => 'Image decode failed'], 500);
        }

        return Response::make(
            $imageData,
            200,
            [
                'Content-Type' => $menuMakanan->foto_mime_type ?? 'image/jpeg',
                'Content-Disposition' => 'inline; filename="' . ($menuMakanan->foto_name ?? 'image.jpg') . '"',
                'Cache-Control' => 'public, max-age=31536000',
            ]
        );
    }

    /**
     * Get base64 encoded image for a specific menu item.
     * This endpoint can be used when base64 format is specifically needed.
     */
    public function getImageBase64(MenuMakanan $menuMakanan)
    {
        if (!$menuMakanan->foto) {
            return response()->json(['error' => 'Image not found'], 404);
        }

        $mimeType = $menuMakanan->foto_mime_type ?? 'image/jpeg';
        
        return response()->json([
            'image_data' => "data:{$mimeType};base64,{$menuMakanan->foto}",
            'mime_type' => $mimeType,
            'filename' => $menuMakanan->foto_name ?? 'image.jpg'
        ]);
    }

    /**
     * Toggle menu harian (aktif/nonaktif).
     */
    public function toggleHarian(Request $request, MenuMakanan $menuMakanan)
    {
        $action = $request->input('action'); // 'aktifkan' atau 'nonaktifkan'
        $tanggal = Carbon::now()->toDateString();

        if ($action === 'aktifkan') {
            $request->validate([
                'kuota_tersedia' => 'required|integer|min:1',
            ]);
            // Cek apakah sudah ada menu harian aktif hari ini
            $existing = MenuHarian::where('menu_makanan_id', $menuMakanan->id)
                ->where('tanggal', $tanggal)
                ->where('status', 'tersedia')
                ->first();
            if ($existing) {
                return response()->json(['error' => 'Menu sudah aktif hari ini'], 422);
            }
            $menuHarian = MenuHarian::create([
                'menu_makanan_id' => $menuMakanan->id,
                'tanggal' => $tanggal,
                'kuota_tersedia' => $request->kuota_tersedia,
                'sisa_stok' => $request->kuota_tersedia,
                'status' => 'tersedia',
                'waktu_mulai_jual' => Carbon::now()->format('H:i:s'),
            ]);
            return response()->json(['message' => 'Menu diaktifkan', 'menu_harian' => $menuHarian]);
        } elseif ($action === 'nonaktifkan') {
            $menuHarian = MenuHarian::where('menu_makanan_id', $menuMakanan->id)
                ->where('tanggal', $tanggal)
                ->where('status', 'tersedia')
                ->first();
            if (!$menuHarian) {
                return response()->json(['error' => 'Menu tidak aktif hari ini'], 422);
            }
            $menuHarian->update([
                'status' => 'tidak_dijual',
                'waktu_selesai_jual' => Carbon::now()->format('H:i:s'),
            ]);
            return response()->json(['message' => 'Menu dinonaktifkan']);
        }
        return response()->json(['error' => 'Aksi tidak valid'], 400);
    }

    /**
     * Hitung dan update jumlah nutrisi pada menu_makanans.
     * Jumlahkan semua nilai dari komposisi bahan baku yang terkait.
     */
    private function updateMenuMakananTotals($menuMakananId)
    {
        $komposisis = \App\Models\KomposisiMakanan::with('bahanBaku')
            ->where('menu_makanan_id', $menuMakananId)
            ->get();

        $jumlahProtein = 0.0;
        $jumlahKarbohidrat = 0.0;
        $jumlahLemak = 0.0;
        $jumlahJejakKarbon = 0.0;

        foreach ($komposisis as $item) {
            if ($item->bahanBaku) {
                // Ambil jumlah bahan yang digunakan pada komposisi
                $jumlah = floatval($item->jumlah_bahan);
                $jumlahBaku = floatval($item->bahanBaku->jumlah_bahan);

                // Hitung proporsional berdasarkan jumlah bahan yang digunakan
                if ($jumlah > 0 && $jumlahBaku > 0) {
                    $factor = $jumlah / $jumlahBaku;
                    $jumlahProtein += $factor * floatval($item->bahanBaku->protein);
                    $jumlahKarbohidrat += $factor * floatval($item->bahanBaku->karbohidrat);
                    $jumlahLemak += $factor * floatval($item->bahanBaku->lemak);
                    $jumlahJejakKarbon += $factor * floatval($item->bahanBaku->jejak_karbon);
                }
            }
        }

        // Update field jumlah_* di menu_makanans
        \App\Models\MenuMakanan::where('id', $menuMakananId)->update([
            'jumlah_protein' => round($jumlahProtein, 2),
            'jumlah_karbohidrat' => round($jumlahKarbohidrat, 2),
            'jumlah_lemak' => round($jumlahLemak, 2),
            'jumlah_jejak_karbon' => round($jumlahJejakKarbon, 2),
        ]);
    }
}