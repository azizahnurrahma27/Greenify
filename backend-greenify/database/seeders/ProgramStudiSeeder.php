<?php

namespace Database\Seeders;

use App\Models\ProgramStudi;
use Illuminate\Database\Seeder;

class ProgramStudiSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $data = [
            ['nama' => 'Sistem Informasi', 'jenjang' => 'S1'],
            ['nama' => 'Informatika', 'jenjang' => 'S1'],
            ['nama' => 'Bisnis Digital', 'jenjang' => 'D3'],
        ];

        foreach ($data as $item) {
            ProgramStudi::create($item);
        }
    }
}
