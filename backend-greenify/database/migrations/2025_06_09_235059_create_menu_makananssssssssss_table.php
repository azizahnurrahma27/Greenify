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
        Schema::create('menu_makanans', function (Blueprint $table) {
            $table->id();
            $table->string('nama_makanan');
            $table->text('deskripsi')->nullable();
            $table->decimal('harga', 10, 2);
            $table->foreignId('kategori_makanan_id')->nullable()->constrained('kategori_makanans')->onDelete('set null');
            $table->boolean('status_sehat')->default(false);
            $table->longText('foto')->nullable(); // Menggunakan longText untuk menyimpan base64 encoded image
            $table->string('foto_mime_type')->nullable(); // Menyimpan tipe MIME gambar
            $table->string('foto_name')->nullable(); // Menyimpan nama file asli
            $table->decimal('jumlah_protein', 6, 2)->nullable(); // Protein per satuan bahan baku
            $table->decimal('jumlah_karbohidrat', 6, 2)->nullable(); // Karbohidrat per satuan bahan baku
            $table->decimal('jumlah_lemak', 6, 2)->nullable(); // Lemak per satuan bahan baku
            $table->decimal('jumlah_jejak_karbon', 8, 2)->nullable();  // Jejak karbon per unit bahan baku (misalnya, dalam gram CO2 per kilogram)
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('menu_makanans');
    }
};