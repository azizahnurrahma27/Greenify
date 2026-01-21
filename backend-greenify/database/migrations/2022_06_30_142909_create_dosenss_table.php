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
        Schema::create('dosens', function (Blueprint $table) {
            $table->id();
            $table->string('nama');
            $table->integer('NIDN')->unique();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->enum('status', ['Aktif', 'Tidak Aktif'])->default('Aktif');
            $table->decimal('jumlah_saldo', 10, 2);
            $table->integer('total_koin')->default(0); // Jumlah saldo yang dimiliki mahasiswa
            $table->decimal('jumlah_jejak_karbon', 8, 2)->nullable();  // Jejak karbon per unit bahan baku (misalnya, dalam gram CO2 per kilogram)
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('dosens');
    }
};
