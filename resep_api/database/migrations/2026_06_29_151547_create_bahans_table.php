<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('bahan', function (Blueprint $table) {

            $table->id();

            $table->foreignId('resep_id')
                  ->constrained('resep')
                  ->cascadeOnDelete();

            $table->string('nama_bahan');

            $table->string('jumlah');

            $table->string('satuan');

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('bahan');
    }
};