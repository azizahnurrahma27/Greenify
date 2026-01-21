<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class KomposisiMakanan extends Model
{
    /** @use HasFactory<\Database\Factories\KomposisiMakananFactory> */
    use HasFactory;

    protected $fillable = [
        'menu_makanan_id',
        'bahan_baku_id',
        'jumlah_bahan',
        'satuan',
    ];

    protected $casts = [
        'jumlah_bahan' => 'decimal:2',
    ];

    public function menuMakanan()
    {
        return $this->belongsTo(MenuMakanan::class);
    }

    public function bahanBaku()
    {
        return $this->belongsTo(BahanBaku::class);
    }
}
