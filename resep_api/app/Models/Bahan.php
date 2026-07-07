<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Bahan extends Model
{

    protected $table='bahan';

    protected $fillable=[

        'resep_id',

        'nama_bahan',

        'jumlah',

        'satuan'

    ];

    public function resep()
    {

        return $this->belongsTo(Resep::class);

    }

}