<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('langkah', function (Blueprint $table) {

            $table->id();

            $table->foreignId('resep_id')
                  ->constrained('resep')
                  ->cascadeOnDelete();

            $table->integer('urutan');

            $table->text('deskripsi');

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('langkah');
    }
};