<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\BahanBakuController;
use App\Http\Controllers\ProgramStudiController;
use App\Http\Controllers\KategoriMakananController;
use App\Http\Controllers\MenuMakananController;
use App\Http\Controllers\KomposisiMakananController;
use App\Http\Controllers\MenuHarianController;
use App\Http\Controllers\MahasiswaController;
use App\Http\Controllers\PesananController;
use App\Http\Controllers\DosenController;
use App\Http\Controllers\EdukasiController;
use App\Http\Controllers\MassangeController;
use App\Http\Controllers\PemenangSpinController;

// Bahan Baku routes
Route::get('/bahan-baku', [BahanBakuController::class, 'index']);
Route::post('/bahan-baku', [BahanBakuController::class, 'store']);
Route::get('/bahan-baku/search', [BahanBakuController::class, 'search']);
Route::get('/bahan-baku/{id}', [BahanBakuController::class, 'show']);
Route::put('/bahan-baku/{id}', [BahanBakuController::class, 'update']);
Route::delete('/bahan-baku/{id}', [BahanBakuController::class, 'destroy']);

// Kategori Makanan routes
Route::get('/kategori-makanan', [KategoriMakananController::class, 'index']);
Route::post('/kategori-makanan', [KategoriMakananController::class, 'store']);
Route::get('/kategori-makanan/search', [KategoriMakananController::class, 'search']);
Route::get('/kategori-makanan/{kategoriMakanan}', [KategoriMakananController::class, 'show']);
Route::put('/kategori-makanan/{kategoriMakanan}', [KategoriMakananController::class, 'update']);
Route::delete('/kategori-makanan/{kategoriMakanan}', [KategoriMakananController::class, 'destroy']);

// Menu Makanan routes
Route::get('/menu-makanan', [MenuMakananController::class, 'index']);
Route::post('/menu-makanan', [MenuMakananController::class, 'store']);
Route::get('/menu-makanan/search', [MenuMakananController::class, 'search']);
Route::get('/menu-makanan/{menuMakanan}', [MenuMakananController::class, 'show']);
Route::put('/menu-makanan/{menuMakanan}', [MenuMakananController::class, 'update']);
Route::delete('/menu-makanan/{menuMakanan}', [MenuMakananController::class, 'destroy']);
Route::get('/menu-makanan/{menuMakanan}/image', [MenuMakananController::class, 'getImage']);
Route::get('/menu-makanan/{menuMakanan}/image-base64', [MenuMakananController::class, 'getImageBase64']);
Route::post('/menu-makanan/{menuMakanan}/toggle-harian', [\App\Http\Controllers\MenuMakananController::class, 'toggleHarian']);

// Komposisi Makanan routes
Route::get('/komposisi-makanan', [KomposisiMakananController::class, 'index']);
Route::post('/komposisi-makanan', [KomposisiMakananController::class, 'store']);
Route::get('/komposisi-makanan/{id}', [KomposisiMakananController::class, 'show']);
Route::put('/komposisi-makanan/{id}', [KomposisiMakananController::class, 'update']);
Route::delete('/komposisi-makanan/{id}', [KomposisiMakananController::class, 'destroy']);

// Menu Harian routes
Route::get('/menu-harian', [MenuHarianController::class, 'index']);
Route::post('/menu-harian', [MenuHarianController::class, 'store']);
Route::get('/menu-harian/{menuHarian}', [MenuHarianController::class, 'show']);
Route::put('/menu-harian/{menuHarian}', [MenuHarianController::class, 'update']);
Route::delete('/menu-harian/{menuHarian}', [MenuHarianController::class, 'destroy']);

// Auth routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);
    
    // Mahasiswa routes - moved inside auth middleware
    Route::post('/mahasiswa', [MahasiswaController::class, 'store']);
    Route::get('/mahasiswa/by-user/{user_id}', [MahasiswaController::class, 'showByUserId']);
    Route::get('/mahasiswa/top-customers', [MahasiswaController::class, 'getTopCustomers']);
    Route::post('/mahasiswa/update-coin', [MahasiswaController::class, 'updateCoin']);
    Route::post('/mahasiswa/spin-winner', [MahasiswaController::class, 'spinWinner']); // <-- TAMBAHKAN INI
    
    // Pesanan routes
    Route::get('/pesanan/pending-count', [PesananController::class, 'getPendingCount']);
    Route::get('/pesanan/laporan-keuangan', [PesananController::class, 'laporanKeuangan']);
    Route::get('/pesanan/total-penjualan-hari-ini', [PesananController::class, 'getTotalPenjualanHariIni']); // <--- Tambahkan ini
    Route::get('/pesanan', [PesananController::class, 'index']);
    Route::post('/pesanan', [PesananController::class, 'store']);
    Route::get('/pesanan/{pesanan}', [PesananController::class, 'show']);
    Route::post('/pesanan/{pesanan}/status', [PesananController::class, 'updateStatus']);
    
    // Program Studi routes
    Route::get('/program-studi', [ProgramStudiController::class, 'index']);
    Route::post('/program-studi', [ProgramStudiController::class, 'store']);
    Route::get('/program-studi/search', [ProgramStudiController::class, 'search']);
    Route::get('/program-studi/{programStudi}', [ProgramStudiController::class, 'show']);
    Route::put('/program-studi/{programStudi}', [ProgramStudiController::class, 'update']);
    Route::delete('/program-studi/{programStudi}', [ProgramStudiController::class, 'destroy']);
    
    // Dosen routes
    Route::post('/dosen', [DosenController::class, 'store']);
    Route::get('/dosen/by-user/{user_id}', [DosenController::class, 'showByUserId']);
    
    // Edukasi routes
    Route::get('/edukasi', [EdukasiController::class, 'index']);
    Route::post('/edukasi', [EdukasiController::class, 'store']);
    Route::get('/edukasi/search', [EdukasiController::class, 'search']);
    Route::get('/edukasi/{edukasi}', [EdukasiController::class, 'show']);
    Route::get('/edukasi/{edukasi}/image', [EdukasiController::class, 'getImage']);
    Route::get('/edukasi/{edukasi}/image-base64', [EdukasiController::class, 'getImageBase64']);
    Route::put('/edukasi/{edukasi}', [EdukasiController::class, 'update']);
    Route::delete('/edukasi/{edukasi}', [EdukasiController::class, 'destroy']);
    
    // Message routes
    Route::get('/messages', [MassangeController::class, 'index']);
    Route::post('/messages', [MassangeController::class, 'store']);
    Route::post('/messages/{id}/read', [MassangeController::class, 'markAsRead']);
    Route::get('/messages/unread-count', [MassangeController::class, 'getUnreadCount']);
    
    // Pemenang Spin routes
    Route::get('/pemenang-spin', [PemenangSpinController::class, 'index']);
    Route::post('/pemenang-spin', [PemenangSpinController::class, 'store']);
    Route::post('/pemenang-spin/{id}/claim', [PemenangSpinController::class, 'claim']);
});

// Fallback route for unmatched API endpoints (always keep this as the last route)
Route::fallback(function () {
    return response()->json([
        'error' => 'API endpoint not found'
    ], 404);
});