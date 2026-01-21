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
        Schema::create('bahan_bakus', function (Blueprint $table) {
            $table->id();
            $table->string('nama_bahan'); // Nama bahan baku
            $table->string('jumlah_bahan');
            $table->string('satuan')->default('gram');
            $table->decimal('kalori', 6, 2)->nullable(); // Kalori per satuan bahan baku
            $table->decimal('protein', 6, 2)->nullable(); // Protein per satuan bahan baku
            $table->decimal('karbohidrat', 6, 2)->nullable(); // Karbohidrat per satuan bahan baku
            $table->decimal('lemak', 6, 2)->nullable(); // Lemak per satuan bahan baku
            $table->decimal('jejak_karbon', 8, 2);  // Jejak karbon per unit bahan baku (misalnya, dalam gram CO2 per kilogram)
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('bahan_bakus');
    }
};
