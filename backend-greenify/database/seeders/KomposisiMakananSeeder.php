<?php

namespace Database\Seeders;

use App\Models\KomposisiMakanan;
use Illuminate\Database\Seeder;

class KomposisiMakananSeeder extends Seeder
{
    public function run(): void
    {
        $komposisiData = [
            // 1. Nasi Goreng Sayur (menu_makanan_id = 1)
            [ 'menu_makanan_id' => 1, 'bahan_baku_id' => 1, 'jumlah_bahan' => 150, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 1, 'bahan_baku_id' => 3, 'jumlah_bahan' => 1, 'satuan' => 'butir' ],
            [ 'menu_makanan_id' => 1, 'bahan_baku_id' => 11, 'jumlah_bahan' => 50, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 1, 'bahan_baku_id' => 12, 'jumlah_bahan' => 30, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 1, 'bahan_baku_id' => 18, 'jumlah_bahan' => 10, 'satuan' => 'ml' ],

            // 2. Gado-gado (menu_makanan_id = 2)
            [ 'menu_makanan_id' => 2, 'bahan_baku_id' => 8, 'jumlah_bahan' => 100, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 2, 'bahan_baku_id' => 9, 'jumlah_bahan' => 80, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 2, 'bahan_baku_id' => 12, 'jumlah_bahan' => 50, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 2, 'bahan_baku_id' => 16, 'jumlah_bahan' => 30, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 2, 'bahan_baku_id' => 10, 'jumlah_bahan' => 100, 'satuan' => 'gram' ],

            // 3. Ayam Panggang Sehat (menu_makanan_id = 3)
            [ 'menu_makanan_id' => 3, 'bahan_baku_id' => 2, 'jumlah_bahan' => 150, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 3, 'bahan_baku_id' => 14, 'jumlah_bahan' => 80, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 3, 'bahan_baku_id' => 11, 'jumlah_bahan' => 60, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 3, 'bahan_baku_id' => 19, 'jumlah_bahan' => 10, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 3, 'bahan_baku_id' => 5, 'jumlah_bahan' => 15, 'satuan' => 'gram' ],

            // 4. Salmon Teriyaki Bowl (menu_makanan_id = 4)
            [ 'menu_makanan_id' => 4, 'bahan_baku_id' => 7, 'jumlah_bahan' => 120, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 4, 'bahan_baku_id' => 1, 'jumlah_bahan' => 150, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 4, 'bahan_baku_id' => 14, 'jumlah_bahan' => 70, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 4, 'bahan_baku_id' => 11, 'jumlah_bahan' => 50, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 4, 'bahan_baku_id' => 19, 'jumlah_bahan' => 10, 'satuan' => 'gram' ],

            // 5. Capcay Tahu Tempe (menu_makanan_id = 5)
            [ 'menu_makanan_id' => 5, 'bahan_baku_id' => 8, 'jumlah_bahan' => 100, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 5, 'bahan_baku_id' => 9, 'jumlah_bahan' => 100, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 5, 'bahan_baku_id' => 14, 'jumlah_bahan' => 80, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 5, 'bahan_baku_id' => 11, 'jumlah_bahan' => 60, 'satuan' => 'gram' ],
            [ 'menu_makanan_id' => 5, 'bahan_baku_id' => 4, 'jumlah_bahan' => 20, 'satuan' => 'gram' ]
        ];

        foreach ($komposisiData as $komposisi) {
            KomposisiMakanan::create($komposisi);
        }
    }
}