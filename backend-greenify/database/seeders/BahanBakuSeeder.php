<?php
namespace Database\Seeders;
use App\Models\BahanBaku;
use Illuminate\Database\Seeder;

class BahanBakuSeeder extends Seeder
{
    public function run(): void
    {
        $bahanBakus = [
            [
                'nama_bahan' => 'Beras Putih',
                'jumlah_bahan' => '1000',
                'satuan' => 'gram',
                'kalori' => 365.00,
                'protein' => 7.13,
                'karbohidrat' => 80.00,
                'lemak' => 0.66,
                'jejak_karbon' => 2.70
            ],
            [
                'nama_bahan' => 'Ayam Dada',
                'jumlah_bahan' => '500',
                'satuan' => 'gram',
                'kalori' => 165.00,
                'protein' => 31.00,
                'karbohidrat' => 0.00,
                'lemak' => 3.60,
                'jejak_karbon' => 6.90
            ],
            [
                'nama_bahan' => 'Telur Ayam',
                'jumlah_bahan' => '10',
                'satuan' => 'butir',
                'kalori' => 155.00,
                'protein' => 13.00,
                'karbohidrat' => 1.10,
                'lemak' => 11.00,
                'jejak_karbon' => 4.20
            ],
            [
                'nama_bahan' => 'Cabai Merah',
                'jumlah_bahan' => '250',
                'satuan' => 'gram',
                'kalori' => 40.00,
                'protein' => 1.87,
                'karbohidrat' => 9.46,
                'lemak' => 0.44,
                'jejak_karbon' => 0.30
            ],
            [
                'nama_bahan' => 'Bawang Merah',
                'jumlah_bahan' => '200',
                'satuan' => 'gram',
                'kalori' => 40.00,
                'protein' => 1.10,
                'karbohidrat' => 9.34,
                'lemak' => 0.10,
                'jejak_karbon' => 0.30
            ],
            [
                'nama_bahan' => 'Daging Sapi',
                'jumlah_bahan' => '500',
                'satuan' => 'gram',
                'kalori' => 250.00,
                'protein' => 26.00,
                'karbohidrat' => 0.00,
                'lemak' => 15.00,
                'jejak_karbon' => 60.00
            ],
            [
                'nama_bahan' => 'Ikan Salmon',
                'jumlah_bahan' => '500',
                'satuan' => 'gram',
                'kalori' => 208.00,
                'protein' => 25.44,
                'karbohidrat' => 0.00,
                'lemak' => 12.35,
                'jejak_karbon' => 11.90
            ],
            [
                'nama_bahan' => 'Tahu',
                'jumlah_bahan' => '300',
                'satuan' => 'gram',
                'kalori' => 76.00,
                'protein' => 8.08,
                'karbohidrat' => 1.88,
                'lemak' => 4.78,
                'jejak_karbon' => 3.00
            ],
            [
                'nama_bahan' => 'Tempe',
                'jumlah_bahan' => '300',
                'satuan' => 'gram',
                'kalori' => 193.00,
                'protein' => 20.29,
                'karbohidrat' => 7.64,
                'lemak' => 10.80,
                'jejak_karbon' => 2.20
            ],
            [
                'nama_bahan' => 'Kentang',
                'jumlah_bahan' => '800',
                'satuan' => 'gram',
                'kalori' => 77.00,
                'protein' => 2.05,
                'karbohidrat' => 17.49,
                'lemak' => 0.09,
                'jejak_karbon' => 0.30
            ],
            [
                'nama_bahan' => 'Wortel',
                'jumlah_bahan' => '400',
                'satuan' => 'gram',
                'kalori' => 41.00,
                'protein' => 0.93,
                'karbohidrat' => 9.58,
                'lemak' => 0.24,
                'jejak_karbon' => 0.30
            ],
            [
                'nama_bahan' => 'Bayam',
                'jumlah_bahan' => '300',
                'satuan' => 'gram',
                'kalori' => 23.00,
                'protein' => 2.86,
                'karbohidrat' => 3.63,
                'lemak' => 0.39,
                'jejak_karbon' => 0.20
            ],
            [
                'nama_bahan' => 'Tomat',
                'jumlah_bahan' => '500',
                'satuan' => 'gram',
                'kalori' => 18.00,
                'protein' => 0.88,
                'karbohidrat' => 3.89,
                'lemak' => 0.20,
                'jejak_karbon' => 1.40
            ],
            [
                'nama_bahan' => 'Brokoli',
                'jumlah_bahan' => '400',
                'satuan' => 'gram',
                'kalori' => 34.00,
                'protein' => 2.82,
                'karbohidrat' => 6.64,
                'lemak' => 0.37,
                'jejak_karbon' => 0.30
            ],
            [
                'nama_bahan' => 'Jagung',
                'jumlah_bahan' => '300',
                'satuan' => 'gram',
                'kalori' => 86.00,
                'protein' => 3.27,
                'karbohidrat' => 18.70,
                'lemak' => 1.35,
                'jejak_karbon' => 1.10
            ],
            [
                'nama_bahan' => 'Kacang Hijau',
                'jumlah_bahan' => '200',
                'satuan' => 'gram',
                'kalori' => 347.00,
                'protein' => 23.86,
                'karbohidrat' => 62.62,
                'lemak' => 1.15,
                'jejak_karbon' => 0.80
            ],
            [
                'nama_bahan' => 'Santan Kelapa',
                'jumlah_bahan' => '400',
                'satuan' => 'ml',
                'kalori' => 230.00,
                'protein' => 2.29,
                'karbohidrat' => 5.54,
                'lemak' => 23.84,
                'jejak_karbon' => 0.70
            ],
            [
                'nama_bahan' => 'Minyak Kelapa Sawit',
                'jumlah_bahan' => '100',
                'satuan' => 'ml',
                'kalori' => 884.00,
                'protein' => 0.00,
                'karbohidrat' => 0.00,
                'lemak' => 100.00,
                'jejak_karbon' => 10.90
            ],
            [
                'nama_bahan' => 'Bawang Putih',
                'jumlah_bahan' => '100',
                'satuan' => 'gram',
                'kalori' => 149.00,
                'protein' => 6.36,
                'karbohidrat' => 33.06,
                'lemak' => 0.50,
                'jejak_karbon' => 0.40
            ],
            [
                'nama_bahan' => 'Keju Cheddar',
                'jumlah_bahan' => '200',
                'satuan' => 'gram',
                'kalori' => 403.00,
                'protein' => 24.90,
                'karbohidrat' => 1.28,
                'lemak' => 33.14,
                'jejak_karbon' => 13.50
            ]
        ];

        foreach ($bahanBakus as $bahan) {
            BahanBaku::create($bahan);
        }
    }
}