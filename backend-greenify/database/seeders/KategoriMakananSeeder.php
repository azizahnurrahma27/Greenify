<?php

namespace Database\Seeders;

use App\Models\KategoriMakanan;
use Illuminate\Database\Seeder;

class KategoriMakananSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $kategoris = [
            ['nama_kategori' => 'Makanan Sehat'], // ID 1
            ['nama_kategori' => 'Protein'], // ID 2
            ['nama_kategori' => 'Vegetarian'], // ID 3
            ['nama_kategori' => 'Sup'], // ID 4
            ['nama_kategori' => 'Salad & Dessert'], // ID 5
        ];

        foreach ($kategoris as $kategori) {
            KategoriMakanan::create($kategori);
        }
    }
}