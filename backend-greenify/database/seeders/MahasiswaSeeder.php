<?php

namespace Database\Seeders;

use App\Models\Mahasiswa;
use App\Models\ProgramStudi;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class MahasiswaSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Ambil program studi berdasarkan urutan
        $programStudis = ProgramStudi::all();
        if ($programStudis->count() < 1) {
            $this->command->warn('Tidak ada data program studi. MahasiswaSeeder dilewati.');
            return;
        }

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
            $email = Str::slug($name, '.') . '@student.greenify.com';
            $user = User::where('email', $email)->first();

            if ($user) {
                Mahasiswa::create([
                    'user_id' => $user->id,
                    'npm' => '23010' . str_pad($index + 1, 3, '0', STR_PAD_LEFT), // contoh: 23010001
                    'program_studi_id' => $programStudis[$index % $programStudis->count()]->id, // Putar 3 prodi
                    'nama' => $name,
                    'status' => 'Aktif',
                    'jumlah_pesanan' => rand(0, 20),
                    'jumlah_saldo' => rand(100000, 500000),
                    'total_koin' => rand(10, 100),
                    'jumlah_jejak_karbon' => rand(100, 500) / 10, // misal 10.0 - 50.0
                ]);
            }
        }
    }
}
