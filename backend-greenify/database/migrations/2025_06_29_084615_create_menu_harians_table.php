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
        Schema::create('menu_harians', function (Blueprint $table) {
            $table->id();
            $table->foreignId('menu_makanan_id')->constrained('menu_makanans')->onDelete('cascade');
            $table->date('tanggal');
            $table->integer('kuota_tersedia');
            $table->integer('sisa_stok');
            $table->enum('status', ['tersedia', 'habis', 'tidak_dijual'])->default('tersedia');
            $table->time('waktu_mulai_jual')->nullable();
            $table->time('waktu_selesai_jual')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('menu_harians');
    }
};
