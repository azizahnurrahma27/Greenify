<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class MenuHarian extends Model
{
    /** @use HasFactory<\Database\Factories\MenuHarianFactory> */
    use HasFactory;

     protected static function boot()
    {
        parent::boot();
        static::updating(function ($menuHarian) {
            if ($menuHarian->isDirty('sisa_stok') && $menuHarian->sisa_stok == 0 && $menuHarian->status !== 'habis') {
                $menuHarian->status = 'habis';
                $menuHarian->waktu_selesai_jual = now()->format('H:i:s');
            }
        });
    }

    protected $table = 'menu_harians';

    protected $fillable = [
        'menu_makanan_id',
        'tanggal',
        'kuota_tersedia',
        'sisa_stok',
        'status',
        'waktu_mulai_jual',
        'waktu_selesai_jual' 
    ];

    public function menuMakanan()
    {
        return $this->belongsTo(MenuMakanan::class, 'menu_makanan_id');
    }

    public function detailPesanans()
    {
        return $this->hasMany(DetailPesanan::class, 'menu_harian_id');
    }
}
