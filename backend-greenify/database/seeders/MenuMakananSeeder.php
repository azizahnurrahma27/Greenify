<?php

namespace Database\Seeders;

use App\Models\MenuMakanan;
use Illuminate\Database\Seeder;

class MenuMakananSeeder extends Seeder
{
    public function run(): void
    {
        $menuItems = [
            [
                'id' => 1,
                'nama_makanan' => 'Nasi Goreng Sayur',
                'deskripsi' => 'Nasi goreng dengan berbagai sayuran segar seperti wortel, bayam, dan minyak kelapa',
                'harga' => 15000,
                'kategori_makanan_id' => 1,
                'status_sehat' => true,
                'jumlah_protein' => 7.13 + 13.00 + 0.93 + 2.86 + 0.00,
                'jumlah_karbohidrat' => 80.00 + 1.10 + 9.58 + 3.63 + 0.00,
                'jumlah_lemak' => 0.66 + 11.00 + 0.24 + 0.39 + 100.00,
                'jumlah_jejak_karbon' => 2.70 + 4.20 + 0.30 + 0.20 + 10.90
            ],
            [
                'id' => 2,
                'nama_makanan' => 'Gado-gado',
                'deskripsi' => 'Sayuran dengan bumbu kacang dan tambahan tahu tempe',
                'harga' => 12000,
                'kategori_makanan_id' => 1,
                'status_sehat' => true,
                'jumlah_protein' => 8.08 + 20.29 + 2.86 + 23.86 + 2.05,
                'jumlah_karbohidrat' => 1.88 + 7.64 + 3.63 + 62.62 + 17.49,
                'jumlah_lemak' => 4.78 + 10.80 + 0.39 + 1.15 + 0.09,
                'jumlah_jejak_karbon' => 3.00 + 2.20 + 0.20 + 0.80 + 0.30
            ],
            [
                'id' => 3,
                'nama_makanan' => 'Ayam Panggang Sehat',
                'deskripsi' => 'Ayam panggang disajikan dengan brokoli, wortel, dan bawang',
                'harga' => 18000,
                'kategori_makanan_id' => 1,
                'status_sehat' => true,
                'jumlah_protein' => 31.00 + 2.82 + 0.93 + 6.36 + 1.10,
                'jumlah_karbohidrat' => 0.00 + 6.64 + 9.58 + 33.06 + 9.34,
                'jumlah_lemak' => 3.60 + 0.37 + 0.24 + 0.50 + 0.10,
                'jumlah_jejak_karbon' => 6.90 + 0.30 + 0.30 + 0.40 + 0.30
            ],
            [
                'id' => 4,
                'nama_makanan' => 'Salmon Teriyaki Bowl',
                'deskripsi' => 'Salmon teriyaki disajikan dengan nasi dan sayuran',
                'harga' => 25000,
                'kategori_makanan_id' => 1,
                'status_sehat' => true,
                'jumlah_protein' => 25.44 + 7.13 + 2.82 + 0.93 + 2.05,
                'jumlah_karbohidrat' => 0.00 + 80.00 + 6.64 + 9.58 + 17.49,
                'jumlah_lemak' => 12.35 + 0.66 + 0.37 + 0.24 + 0.09,
                'jumlah_jejak_karbon' => 11.90 + 2.70 + 0.30 + 0.30 + 0.30
            ],
            [
                'id' => 5,
                'nama_makanan' => 'Capcay Tahu Tempe',
                'deskripsi' => 'Tumis sayur dengan tahu, tempe, dan cabai merah',
                'harga' => 13000,
                'kategori_makanan_id' => 1,
                'status_sehat' => true,
                'jumlah_protein' => 8.08 + 20.29 + 2.82 + 0.93 + 1.87,
                'jumlah_karbohidrat' => 1.88 + 7.64 + 6.64 + 9.58 + 9.46,
                'jumlah_lemak' => 4.78 + 10.80 + 0.37 + 0.24 + 0.44,
                'jumlah_jejak_karbon' => 3.00 + 2.20 + 0.30 + 0.30 + 0.30
            ]
        ];

        foreach ($menuItems as $item) {
            MenuMakanan::create($item);
        }
    }
}
