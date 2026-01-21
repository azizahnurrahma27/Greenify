<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('pesanans', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mahasiswa_id')->nullable()->constrained('mahasiswas')->onDelete('cascade');
            $table->foreignId('dosen_id')->nullable()->constrained('dosens')->onDelete('cascade');
            $table->date('tanggal_pesanan');
            $table->time('waktu_pengambilan');
            $table->decimal('total_harga', 10, 2);
            $table->decimal('total_jejak_karbon', 8, 2)->nullable();
            $table->integer('jumlah_pesanan')->default(0); // Jumlah total pesanan
            $table->enum('status', ['menunggu_pembayaran', 'diproses', 'siap_diambil', 'selesai', 'dibatalkan'])->default('menunggu_pembayaran');
            $table->string('metode_pembayaran')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('pesanans');
    }
};
