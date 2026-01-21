<?php

namespace App\Http\Controllers;

use App\Models\Pesanan;
use App\Models\Mahasiswa;
use App\Http\Requests\StorePesananRequest;
use App\Http\Requests\UpdatePesananRequest;
use Illuminate\Http\Request;

class PesananController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
    {
        try {
            $user = $request->user();
            $query = Pesanan::with([
                'detailPesanans.menuHarian.menuMakanan',
                'mahasiswa.user',
                'mahasiswa.programStudi',
                'dosen', // tambahkan eager loading dosen
            ])->orderBy('created_at', 'desc');

            // Filter based on user role
            switch ($user->role) {
                case 'mahasiswa':
                    // Get mahasiswa by user_id instead of getting mahasiswa_id from user
                    $mahasiswa = Mahasiswa::where('user_id', $user->id)->first();
                    if (!$mahasiswa) {
                        return response()->json([
                            'message' => 'Mahasiswa data not found'
                        ], 404);
                    }
                    $query->where('mahasiswa_id', $mahasiswa->id);
                    break;

                case 'dosen':
                    // Ambil dosen dari tabel dosens berdasarkan user_id
                    $dosen = \App\Models\Dosen::where('user_id', $user->id)->first();
                    if (!$dosen) {
                        return response()->json([
                            'message' => 'Dosen data not found'
                        ], 404);
                    }
                    $dosenProdiId = $dosen->program_studi_id ?? null;
                    // Tampilkan pesanan yang dibuat oleh dosen sendiri (dosen_id == $dosen->id) ATAU pesanan mahasiswa satu prodi
                    $query->where(function($q) use ($dosen, $dosenProdiId) {
                        $q->where('dosen_id', $dosen->id);
                        if ($dosenProdiId) {
                            $q->orWhereHas('mahasiswa', function($q3) use ($dosenProdiId) {
                                $q3->where('program_studi_id', $dosenProdiId);
                            });
                        }
                    });
                    break;

                case 'ibu_kantin':
                    // Ibu kantin can see all orders
                    break;

                default:
                    return response()->json([
                        'message' => 'Unauthorized access'
                    ], 403);
            }

            $pesanan = $query->get();
            return response()->json($pesanan);

        } catch (\Exception $e) {
            \Log::error('Error fetching pesanan: ' . $e->getMessage());
            return response()->json([
                'message' => 'Failed to fetch pesanan',
                'error' => $e->getMessage()
            ], 500);
        }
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
    public function store(StorePesananRequest $request)
    {
        try {
            $user = $request->user();

            $totalHarga = floatval(str_replace(',', '.', $request->total_harga));

            \Log::info('Creating pesanan with data:', [
                'user_id' => $user->id,
                'role' => $user->role,
                'total_harga' => $totalHarga,
                'request_data' => $request->all()
            ]);

            if ($user->role === 'mahasiswa') {
                // Find mahasiswa record by user_id
                $mahasiswa = Mahasiswa::where('user_id', $user->id)->first();
                if (!$mahasiswa) {
                    return response()->json([
                        'message' => 'User is not registered as a mahasiswa'
                    ], 403);
                }
                $pesanan = Pesanan::create([
                    'mahasiswa_id' => $mahasiswa->id,
                    'tanggal_pesanan' => now()->toDateString(),
                    'waktu_pengambilan' => $request->waktu_pengambilan,
                    'total_harga' => $totalHarga,
                    'jumlah_pesanan' => $request->jumlah_pesanan,
                    'status' => 'menunggu_pembayaran',
                    'metode_pembayaran' => $request->metode_pembayaran,
                ]);
            } elseif ($user->role === 'dosen') {
                // Ambil dosen dari tabel dosens berdasarkan user_id
                $dosen = \App\Models\Dosen::where('user_id', $user->id)->first();
                if (!$dosen) {
                    return response()->json([
                        'message' => 'User is not registered as a dosen'
                    ], 403);
                }
                $pesanan = Pesanan::create([
                    'mahasiswa_id' => null,
                    'dosen_id' => $dosen->id,
                    'tanggal_pesanan' => now()->toDateString(),
                    'waktu_pengambilan' => $request->waktu_pengambilan,
                    'total_harga' => $totalHarga,
                    'jumlah_pesanan' => $request->jumlah_pesanan,
                    'status' => 'menunggu_pembayaran',
                    'metode_pembayaran' => $request->metode_pembayaran,
                ]);
            } else {
                return response()->json([
                    'message' => 'User is not allowed to create pesanan'
                ], 403);
            }

            foreach ($request->detail_pesanan as $detail) {
                $pesanan->detailPesanans()->create([
                    'menu_harian_id' => $detail['menu_harian_id'],
                    'jumlah' => $detail['jumlah'],
                    'catatan' => $detail['catatan'] ?? null,
                ]);
            }

            return response()->json($pesanan->load('detailPesanans'), 201);
        } catch (\Exception $e) {
            \Log::error('Failed to create pesanan: ' . $e->getMessage());
            return response()->json([
                'message' => 'Failed to create pesanan',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Display the specified resource.
     */
    public function show(Pesanan $pesanan)
    {
        $user = auth()->user();

        // Cek role dan kepemilikan pesanan
        if ($user->role === 'mahasiswa') {
            if ($pesanan->mahasiswa_id !== ($user->mahasiswa->id ?? null)) {
                return response()->json(['message' => 'Unauthorized'], 403);
            }
        } elseif ($user->role === 'dosen') {
            if ($pesanan->dosen_id !== ($user->dosen->id ?? null)) {
                return response()->json(['message' => 'Unauthorized'], 403);
            }
        } else {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        return response()->json($pesanan->load(['detailPesanans.menuHarian.menuMakanan']));
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(Pesanan $pesanan)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(UpdatePesananRequest $request, Pesanan $pesanan)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Pesanan $pesanan)
    {
        //
    }

    /**
     * Update the status of the specified resource.
     */
    public function updateStatus(Request $request, Pesanan $pesanan)
    {
        try {
            $user = $request->user();
            
            if ($user->role !== 'ibu_kantin') {
                return response()->json([
                    'message' => 'Unauthorized. Only ibu kantin can update order status.'
                ], 403);
            }

            $validStatuses = ['diproses', 'siap_diambil', 'selesai', 'dibatalkan'];
            if (!in_array($request->status, $validStatuses)) {
                return response()->json([
                    'message' => 'Invalid status'
                ], 400);
            }

            $pesanan->update([
                'status' => $request->status
            ]);

            // Update mahasiswa's jumlah_pesanan and reduce menu stock when order is completed
            if ($request->status === 'selesai') {
                // Update mahasiswa's order count
                $mahasiswa = $pesanan->mahasiswa;
                if ($mahasiswa) {
                    $completedOrdersCount = Pesanan::where('mahasiswa_id', $mahasiswa->id)
                        ->where('status', 'selesai')
                        ->count();

                    $mahasiswa->update([
                        'jumlah_pesanan' => $completedOrdersCount
                    ]);

                    // Pastikan relasi sudah di-load
                    $pesanan->load('detailPesanans.menuHarian.menuMakanan');

                    // Hitung total jejak karbon dari menu makanan (bukan dari bahan baku)
                    $totalJejakKarbon = 0;
                    foreach ($pesanan->detailPesanans as $detail) {
                        $menuHarian = $detail->menuHarian;
                        $menuMakanan = $menuHarian ? $menuHarian->menuMakanan : null;
                        if ($menuMakanan && isset($menuMakanan->jumlah_jejak_karbon)) {
                            $totalJejakKarbon += ($menuMakanan->jumlah_jejak_karbon * $detail->jumlah);
                        }
                    }
                    if ($totalJejakKarbon > 0) {
                        // Pastikan jumlah_jejak_karbon tidak null
                        $mahasiswa->jumlah_jejak_karbon = ($mahasiswa->jumlah_jejak_karbon ?? 0) + $totalJejakKarbon;
                        $mahasiswa->save();
                    }
                } else {
                    \Log::warning('Pesanan selesai tanpa mahasiswa_id: pesanan_id=' . $pesanan->id);
                }

                // Reduce stock for each menu item in the order
                foreach ($pesanan->detailPesanans as $detail) {
                    $menuHarian = $detail->menuHarian;
                    \Log::info('Processing menu:', [
                        'menu_id' => $menuHarian->id,
                        'current_stock' => $menuHarian->sisa_stok,
                        'order_quantity' => $detail->jumlah,
                        'status' => $menuHarian->status
                    ]);

                    if ($menuHarian->status === 'tersedia') {
                        $newStock = $menuHarian->sisa_stok - $detail->jumlah;
                        \Log::info('Updating stock:', ['new_stock' => $newStock]);
                        
                        $menuHarian->update([
                            'sisa_stok' => max(0, $newStock)
                        ]);

                        if ($newStock <= 0) {
                            $menuHarian->update([
                                'status' => 'tidak_dijual',
                                'sisa_stok' => 0,
                                'waktu_selesai_jual' => now()->format('H:i:s')
                            ]);
                        }
                        
                        \Log::info('Stock updated:', [
                            'menu_id' => $menuHarian->id,
                            'final_stock' => $menuHarian->fresh()->sisa_stok
                        ]);
                    }
                }
            }

            return response()->json($pesanan->load(['detailPesanans.menuHarian.menuMakanan']));
        } catch (\Exception $e) {
            \Log::error('Error in updateStatus:', [
                'message' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'message' => 'Failed to update status',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get the count of pending orders.
     */
    public function getPendingCount(Request $request)
    {
        try {
            $count = Pesanan::whereIn('status', [
                'menunggu_pembayaran',
                'diproses',
                'siap_diambil',
            ])->count();
            
            return response()->json([
                'success' => true,
                'count' => $count
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to get pending count'
            ], 500);
        }
    }

    /**
     * Laporan keuangan: total semua total_harga dari tabel pesanans.
     * Bisa difilter harian, mingguan, bulanan.
     * Return juga daftar pesanan yang masuk ke pemasukan.
     * Query param: filter=harian|mingguan|bulanan
     */
    public function laporanKeuangan(Request $request)
    {
        try {
            $filter = $request->query('filter'); // harian, mingguan, bulanan, atau null

            // Build base query
            $baseQuery = \App\Models\Pesanan::where('status', 'selesai');

            // Filter by date
            if ($filter === 'harian') {
                $baseQuery->whereDate('created_at', now()->toDateString());
            } elseif ($filter === 'mingguan') {
                $baseQuery->whereBetween('created_at', [
                    now()->startOfWeek(), now()->endOfWeek()
                ]);
            } elseif ($filter === 'bulanan') {
                $baseQuery->whereMonth('created_at', now()->month)
                          ->whereYear('created_at', now()->year);
            }

            // Clone query for sum and for get
            $sumQuery = (clone $baseQuery);
            $listQuery = (clone $baseQuery);

            $total = $sumQuery->sum('total_harga');
            $pesananList = $listQuery->orderBy('created_at', 'desc')->get();

            // Total keseluruhan (semua waktu)
            $totalKeseluruhan = \App\Models\Pesanan::where('status', 'selesai')->sum('total_harga');

            return response()->json([
                'success' => true,
                'total_keuangan' => $total,
                'total_keseluruhan' => $totalKeseluruhan,
                'transaksi' => $pesananList,
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menghitung total keuangan',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Mendapatkan total penjualan laku hari ini (jumlah menu terjual dari pesanan selesai hari ini)
     * Sekarang juga menampilkan daftar makanan yang laku hari ini.
     */
    public function getTotalPenjualanHariIni(Request $request)
    {
        // Ambil tanggal dari query, default hari ini
        $date = $request->query('date') ?? now()->toDateString();

        // Ambil semua pesanan status selesai pada tanggal yang dipilih
        $pesananIds = \App\Models\Pesanan::where('status', 'selesai')
            ->whereDate('created_at', $date)
            ->pluck('id');

        \Log::info('Pesanan selesai pada tanggal:', ['date' => $date, 'ids' => $pesananIds]);

        // Hitung total jumlah dari detail_pesanans yang pesanan_id-nya ada di $pesananIds
        $totalLaku = \App\Models\DetailPesanan::whereIn('pesanan_id', $pesananIds)->sum('jumlah');

        // Ambil daftar makanan yang laku pada tanggal tersebut beserta jumlahnya
        $makananLaku = \App\Models\DetailPesanan::whereIn('pesanan_id', $pesananIds)
            ->join('menu_harians', 'detail_pesanans.menu_harian_id', '=', 'menu_harians.id')
            ->join('menu_makanans', 'menu_harians.menu_makanan_id', '=', 'menu_makanans.id')
            ->select(
                'menu_makanans.id as menu_makanan_id',
                'menu_makanans.nama_makanan',
                \DB::raw('SUM(detail_pesanans.jumlah) as jumlah_terjual')
        )
            ->groupBy('menu_makanans.id', 'menu_makanans.nama_makanan')
            ->orderByDesc('jumlah_terjual')
            ->get();

        \Log::info('Total penjualan laku pada tanggal:', ['date' => $date, 'total' => $totalLaku, 'makanan_laku' => $makananLaku]);

        return response()->json([
            'success' => true,
            'total_penjualan_hari_ini' => $totalLaku,
            'makanan_laku' => $makananLaku,
        ]);
    }
}
