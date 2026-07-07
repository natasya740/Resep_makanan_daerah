<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Resep extends Model
{
    protected $table = 'resep';

    protected $fillable = [
        'user_id',
        'kategori_id',
        'nama_resep',
        'asal_daerah',
        'deskripsi',
        'foto',
        'waktu_memasak',
        'tingkat_kesulitan',
        'status',
        'jenis_masakan',
        'porsi',
        'section'
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function kategori()
    {
        return $this->belongsTo(Kategori::class);
    }

    public function bahan()
    {
        return $this->hasMany(Bahan::class);
    }

    public function langkah()
    {
        return $this->hasMany(Langkah::class);
    }

    public function favorit()
    {
        return $this->hasMany(Favorit::class);
    }

    public function komentar()
    {
        return $this->hasMany(Komentar::class);
    }
}