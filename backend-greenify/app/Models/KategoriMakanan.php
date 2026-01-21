<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class KategoriMakanan extends Model
{
    /** @use HasFactory<\Database\Factories\KategoriMakananFactory> */
    use HasFactory;

    protected $table = 'kategori_makanans'; // Explicitly set table name

    protected $fillable = [
        'nama_kategori',
    ];

    public function menuMakanan()
    {
        return $this->hasMany(MenuMakanan::class, 'kategori_makanan_id');
    }
}
