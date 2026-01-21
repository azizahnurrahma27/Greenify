<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Database\Seeders\BahanBakuSeeder; // Assuming you have a BahanBakuSeeder
use Database\Seeders\KategoriMakananSeeder; // Assuming you have a KategoriMakananSeeder
use Database\Seeders\MenuMakananSeeder; // Assuming you have a MenuMakananSeeder
use Illuminate\Support\Str; // tambahkan ini di bagian atas kalau belum


class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */

public function run(): void
{
    User::factory()->create([
        'name' => 'Test User',
        'email' => 'test@example.com',
    ]);

    User::create([
        'name' => 'Ibu Kantin Palcomtech',
        'email' => 'ibukantinpalcomtech@greenify.com',
        'password' => Hash::make('password123'),
        'role' => 'ibu_kantin',
    ]);

    // Tambahkan Dosen
    User::create([
        'name' => 'Bapak Jaka',
        'email' => 'bapak.jaka@greenify.com',
        'password' => Hash::make('password123'),
        'role' => 'dosen',
    ]);

    // Tambahkan 9 Mahasiswa
    $mahasiswaNames = [
        'Anisa Rahma',
        'Rizky Maulana',
        'Dewi Sartika',
        'Agus Haryanto',
        'Putri Ayu',
        'Fahmi Ramadhan',
        'Nina Amelia',
        'Bagas Saputra',
        'Siti Nurhaliza',
    ];

    foreach ($mahasiswaNames as $index => $name) {
        User::create([
            'name' => $name,
            'email' => Str::slug($name, '.') . '@student.greenify.com', // contoh: anisa.rahma@student.greenify.com
            'password' => Hash::make('password123'),
            'role' => 'mahasiswa',
        ]);
    }

    $this->call([
        BahanBakuSeeder::class,
        KategoriMakananSeeder::class,
        MenuMakananSeeder::class,
        KomposisiMakananSeeder::class,
        ProgramStudiSeeder::class, // Seeder untuk Program Studi
        DosenSeeder::class, // Seeder untuk Dosen
        MahasiswaSeeder::class, // Seeder untuk Mahasiswa
        EdukasiSeeder::class, // Seeder untuk Edukasi
    ]);
}
}
