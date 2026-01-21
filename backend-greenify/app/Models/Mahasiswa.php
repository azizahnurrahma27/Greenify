<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Mahasiswa extends Model
{
    /** @use HasFactory<\Database\Factories\MahasiswaFactory> */
    use HasFactory;

    protected $table = 'mahasiswas';

    protected $fillable = [
        'user_id',
        'nama',
        'npm',
        'program_studi_id',
        'status',
        'jumlah_pesanan',
        'jumlah_saldo',
        'total_koin',
        'jumlah_jejak_karbon'
    ];

    public function programStudi()
    {
        return $this->belongsTo(ProgramStudi::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function pesanans()
    {
        return $this->hasMany(Pesanan::class, 'mahasiswa_id');
    }

    public function pemenangSpins()
    {
        return $this->hasMany(PemenangSpin::class, 'mahasiswa_id');
    }

}
