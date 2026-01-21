<?php

namespace Database\Seeders;

use App\Models\Dosen;
use App\Models\User;
use Illuminate\Database\Seeder;

class DosenSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Ambil user dosen yang sudah dibuat sebelumnya
        $user = User::where('email', 'bapak.jaka@greenify.com')->first();

        if ($user) {
            Dosen::create([
                'nama' => 'Bapak Jaka',
                'NIDN' => 12345678,
                'user_id' => $user->id,
                'status' => 'Aktif',
                'jumlah_saldo' => 500000.00,
                'total_koin' => 100,
                'jumlah_jejak_karbon' => 12.34,
            ]);
        }
    }
}
