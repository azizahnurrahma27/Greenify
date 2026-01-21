<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Massange extends Model
{
    use HasFactory;

    protected $table = 'massanges'; // Pastikan nama tabel sesuai dengan migrasi

    protected $fillable = [
        'pesanan_id', // Jika ada relasi dengan tabel pesanan
        'sender_id',
        'receiver_id',
        'message',
        'read_at'
    ];

    protected $casts = [
        'read_at' => 'datetime'
    ];

    public function sender()
    {
        return $this->belongsTo(User::class, 'sender_id');
    }

    public function receiver()
    {
        return $this->belongsTo(User::class, 'receiver_id');
    }

    public function pesanan()
    {
        return $this->belongsTo(Pesanan::class, 'pesanan_id');
    }
}