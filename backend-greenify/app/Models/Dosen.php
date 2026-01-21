<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Dosen extends Model
{
    /** @use HasFactory<\Database\Factories\DosenFactory> */
    use HasFactory;

    protected $table = 'dosens';

    protected $fillable = [
        'nama',
        'NIDN',
        'user_id',
        'status',
        'jumlah_saldo',
        'jumlah_jejak_karbon', // Jejak karbon per unit bahan baku (misalnya, dalam gram CO2 per kilogram)
        'program_studi_id',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function edukasis()
    {
        return $this->hasMany(Edukasi::class, 'dosen_id');
    }

    public function pesanan()
    {
        return $this->hasMany(Pesanan::class, 'dosen_id');
    }

}
