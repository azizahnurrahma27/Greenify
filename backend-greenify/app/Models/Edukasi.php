<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Edukasi extends Model
{
    /** @use HasFactory<\Database\Factories\EdukasiFactory> */
    use HasFactory;

    protected $table = 'edukasis';

    protected $fillable = [
        'user_id',
        'judul',
        'isi',
        'foto', // Base64 encoded image
        'foto_mime_type', // MIME type of the image
        'foto_name' // Original file name of the image
    ];

     protected $hidden = [
        'foto'
    ];

    protected $casts = [
        'foto' => 'string', // Store as string for base64 encoded image
    ];

    public $timestamps = true;

    public function dosen()
    {
        return $this->belongsTo(Dosen::class, 'dosen_id');
    }

     public function getImageUrlAttribute()
    {
        if ($this->foto) {
            return url("/api/edukasi/{$this->id}/image");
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

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}

