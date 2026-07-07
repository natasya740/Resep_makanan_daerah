<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use App\Models\Resep;

class DemoResepSeeder extends Seeder
{
    public function run(): void
    {
        $recipes = [
            [
                'user_id' => 1,
                'kategori_id' => 1,
                'nama_resep' => 'Rendang Daging',
                'asal_daerah' => 'Sumatera Barat',
                'deskripsi' => 'Rendang adalah masakan daging asli Indonesia yang dihasilkan dari proses memasak suhu rendah dalam waktu lama menggunakan aneka rempah-rempah dan santan.',
                'foto' => '/storage/resep/rendang.jpg',
                'waktu_memasak' => '120',
                'tingkat_kesulitan' => 'Sulit',
                'created_at' => now()->subDays(5),
                'updated_at' => now()->subDays(5),
            ],
            [
                'user_id' => 1,
                'kategori_id' => 1,
                'nama_resep' => 'Sate Padang',
                'asal_daerah' => 'Sumatera Barat',
                'deskripsi' => 'Sate Padang memakai bahan daging sapi, lidah, atau jerohan dengan bumbu kuah kacang kental ditambah cabai yang banyak.',
                'foto' => '/storage/resep/sate_padang.jpg',
                'waktu_memasak' => '45',
                'tingkat_kesulitan' => 'Sedang',
                'created_at' => now()->subDays(3),
                'updated_at' => now()->subDays(3),
            ],
            [
                'user_id' => 1,
                'kategori_id' => 1,
                'nama_resep' => 'Rawon',
                'asal_daerah' => 'Jawa Timur',
                'deskripsi' => 'Rawon adalah masakan sup daging berkuah hitam sebagai campuran bumbu khas yang menggunakan kluwek.',
                'foto' => '/storage/resep/rawon.jpg',
                'waktu_memasak' => '60',
                'tingkat_kesulitan' => 'Sedang',
                'created_at' => now(), // Terkini (Terbaru)
                'updated_at' => now(),
            ],
            [
                'user_id' => 1,
                'kategori_id' => 1,
                'nama_resep' => 'Ayam Bakar',
                'asal_daerah' => 'Jawa',
                'deskripsi' => 'Ayam bakar dengan lumuran kecap manis dan bumbu rempah khas nusantara yang meresap sempurna.',
                'foto' => '/storage/resep/ayam_bakar.jpg',
                'waktu_memasak' => '40',
                'tingkat_kesulitan' => 'Mudah',
                'created_at' => now(), // Terkini (Terbaru)
                'updated_at' => now(),
            ],
        ];

        foreach ($recipes as $recipe) {
            DB::table('resep')->insert($recipe);
        }
    }
}
