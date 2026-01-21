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
        Schema::create('komposisi_makanans', function (Blueprint $table) {
            $table->id();
            $table->foreignId('menu_makanan_id')->constrained('menu_makanans')->onDelete('cascade');
            $table->foreignId('bahan_baku_id')->constrained('bahan_bakus')->onDelete('cascade');
            $table->decimal('jumlah_bahan', 6, 2);  // Jumlah bahan yang digunakan (misalnya, dalam kilogram)
            $table->string('satuan')->default('gram'); // Satuan bahan (gram, kg, ml, dsb)
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('komposisi_makanans');
    }
};
