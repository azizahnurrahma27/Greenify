<?php

// Model: BahanBaku.php
namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class BahanBaku extends Model
{
    use HasFactory;

    protected $fillable = [
        'nama_bahan',
        'jumlah_bahan',
        'satuan',
        'kalori',
        'protein',
        'karbohidrat',
        'lemak',
        'jejak_karbon'
    ];

    protected $casts = [
        'kalori' => 'decimal:2',
        'protein' => 'decimal:2',
        'karbohidrat' => 'decimal:2',
        'lemak' => 'decimal:2',
        'jejak_karbon' => 'decimal:2',
    ];

    public function komposisiMakanans()
    {
        return $this->hasMany(KomposisiMakanan::class);
    }
}
