<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\Mahasiswa;
use App\Models\DetailPesanan;
use App\Models\Messange; // Assuming you have a Messange model for messages

class Pesanan extends Model
{
    /** @use HasFactory<\Database\Factories\PesananFactory> */
    use HasFactory;

    protected $table = 'pesanans';

    protected $fillable = [
        'mahasiswa_id',
        'dosen_id', // Assuming you want to link to a Dosen
        'tanggal_pesanan',
        'waktu_pengambilan',
        'total_harga',
        'jumlah_pesanan',
        'status',
        'metode_pembayaran',
    ];

    public function mahasiswa()
    {
        return $this->belongsTo(Mahasiswa::class);
    }

    public function detailPesanans()
    {
        return $this->hasMany(DetailPesanan::class, 'pesanan_id');
    }

    public function messages()
    {
        return $this->hasMany(Massange::class, 'pesanan_id');
    }

    public function dosen()
    {
        return $this->belongsTo(Dosen::class, 'dosen_id');
    }
}

