<?php

namespace App\Models;

use Laravel\Sanctum\HasApiTokens;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class User extends Authenticatable
{
    use HasApiTokens, Notifiable;

    protected $fillable = [
        'nama',
        'email',
        'password',
        'phone',
        'gender',
        'birth_date',
        'address',
        'city',
        'province',
        'foto',
        'role',
        'status'
    ];

    protected $hidden = [
        'password',
        'remember_token'
    ];

    protected $casts = [
        'password' => 'hashed',
    ];

    public function resep()
    {
        return $this->hasMany(Resep::class);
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