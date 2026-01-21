<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class MenuMakanan extends Model
{
    use HasFactory;

    protected $fillable = [
        'nama_makanan',
        'deskripsi',
        'harga',
        'kategori_makanan_id',
        'status_sehat',
        'foto',
        'foto_mime_type',
        'foto_name',
        'jumlah_protein',
        'jumlah_karbohidrat',
        'jumlah_lemak',
        'jumlah_jejak_karbon'
    ];

    protected $casts = [
        'harga' => 'decimal:2',
        'status_sehat' => 'boolean',
    ];

    // Hide binary data from JSON serialization by default
    protected $hidden = [
        'foto'
    ];

    public function kategoriMakanan()
    {
        return $this->belongsTo(KategoriMakanan::class);
    }

    // Helper method to get image URL
    public function getImageUrlAttribute()
    {
        if ($this->foto) {
            return url("/api/menu-makanan/{$this->id}/image");
        }
        return null;
    }

    // Helper method to get base64 image data
    public function getImageBase64Attribute()
    {
        if ($this->foto) {
            $mimeType = $this->foto_mime_type ?? 'image/jpeg';
            return "data:{$mimeType};base64,{$this->foto}";
        }
        return null;
    }

    public function komposisiMakanans()
    {
        return $this->hasMany(KomposisiMakanan::class);
    }

    public function menuHarian()
    {
        return $this->hasMany(MenuHarian::class);
    }
}