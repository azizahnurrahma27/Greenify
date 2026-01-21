<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DetailPesanan extends Model
{
    /** @use HasFactory<\Database\Factories\DetailPesananFactory> */
    use HasFactory;

    protected $fillable = [
        'pesanan_id',
        'menu_harian_id',
        'jumlah',
        'catatan',
    ];

    public function pesanan()
    {
        return $this->belongsTo(Pesanan::class, 'pesanan_id');
    }

    public function menuHarian()
    {
        return $this->belongsTo(MenuHarian::class, 'menu_harian_id');
    }
    
}
