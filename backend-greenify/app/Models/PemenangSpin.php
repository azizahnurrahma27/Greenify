<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class PemenangSpin extends Model
{
    /** @use HasFactory<\Database\Factories\PemenangSpinFactory> */
    use HasFactory;
    protected $table = 'pemenang_spins'; // Specify the table name if it differs from the model name
    protected $fillable = [
        'mahasiswa_id',
        'klaim', // Foreign key to the Mahasiswa model
    ];

    public function mahasiswa()
    {
        return $this->belongsTo(Mahasiswa::class, 'mahasiswa_id');
    }
}
