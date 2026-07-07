<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Kategori;
use App\Models\Resep;
use App\Models\User;
use App\Models\Bahan;
use App\Models\Langkah;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;

class AdminResepSeeder extends Seeder
{
    public function run()
    {
        // Get Admin User
        $admin = User::where('role', 'admin')->first();
        if (!$admin) {
            $admin = User::create([
                'name' => 'Administrator',
                'email' => 'admin@gmail.com',
                'password' => bcrypt('password'),
                'role' => 'admin'
            ]);
        }

        // Create Categories
        $katMasakanBerat = Kategori::firstOrCreate(['nama_kategori' => 'Masakan Berat']);
        $katAnekaSate = Kategori::firstOrCreate(['nama_kategori' => 'Aneka Sate']);
        $katSupKuah = Kategori::firstOrCreate(['nama_kategori' => 'Sup dan Kuah']);

        // Copy Images from Artifacts
        $artifactPath = 'C:/Users/ASUS-PC/.gemini/antigravity-ide/brain/f83fdeed-96d1-4d66-a3a4-fb0ef940175e';
        $destPath = storage_path('app/public/resep');
        if (!File::exists($destPath)) {
            File::makeDirectory($destPath, 0755, true);
        }

        $images = [
            'rendang.jpg' => 'media__1783251789694.jpg',
            'sate.jpg' => 'media__1783251789852.jpg',
            'rawon.jpg' => 'media__1783251789965.jpg',
            'ayam_bakar.jpg' => 'media__1783251790061.jpg',
        ];

        foreach ($images as $newFile => $artifactFile) {
            $src = "$artifactPath/$artifactFile";
            $dest = "$destPath/$newFile";
            if (File::exists($src)) {
                File::copy($src, $dest);
            }
        }

        // Resep 1: Rendang
        $r1 = Resep::create([
            'user_id' => $admin->id,
            'kategori_id' => $katMasakanBerat->id,
            'nama_resep' => 'Rendang Daging',
            'deskripsi' => 'Rendang merupakan makanan khas Minangkabau yang dimasak menggunakan santan dan berbagai rempah pilihan hingga menghasilkan cita rasa gurih, pedas, dan kaya bumbu. Proses memasaknya membutuhkan waktu lama agar bumbu meresap sempurna ke dalam daging.',
            'waktu_memasak' => 120,
            'porsi' => 4,
            'tingkat_kesulitan' => 'Sulit',
            'foto' => 'resep/rendang.jpg',
            'status' => 'approved',
            'asal_daerah' => 'Sumatera Barat',
            'jenis_masakan' => 'Masakan Daerah',
            'section' => 'populer',
        ]);
        $this->addBahan($r1, [
            '1 kg daging sapi', '1 liter santan', '10 bawang merah', '6 bawang putih',
            '15 cabai merah', '5 cabai rawit', 'Lengkuas', 'Jahe', 'Kunyit', 'Serai',
            'Daun jeruk', 'Daun kunyit', 'Garam', 'Gula', 'Ketumbar'
        ]);
        $this->addLangkah($r1, [
            'Haluskan seluruh bumbu.', 'Tumis bumbu hingga harum.', 'Masukkan santan.',
            'Tambahkan daun kunyit dan serai.', 'Masukkan daging.', 'Masak menggunakan api kecil.',
            'Aduk secara berkala.', 'Masak hingga santan mengering.', 'Bumbu berubah menjadi coklat tua.', 'Sajikan.'
        ]);

        // Resep 2: Sate Padang
        $r2 = Resep::create([
            'user_id' => $admin->id,
            'kategori_id' => $katAnekaSate->id,
            'nama_resep' => 'Sate Padang',
            'deskripsi' => 'Sate Padang merupakan sate khas Sumatera Barat yang menggunakan daging sapi dengan kuah kental berbumbu rempah dan tepung beras sehingga memiliki rasa gurih dan pedas yang khas.',
            'waktu_memasak' => 45,
            'porsi' => 4,
            'tingkat_kesulitan' => 'Sedang',
            'foto' => 'resep/sate.jpg',
            'status' => 'approved',
            'asal_daerah' => 'Sumatera Barat',
            'jenis_masakan' => 'Masakan Daerah',
            'section' => 'populer',
        ]);
        $this->addBahan($r2, [
            '700 gram daging sapi', 'Tusuk sate', 'Bawang merah', 'Bawang putih',
            'Ketumbar', 'Jintan', 'Jahe', 'Lengkuas', 'Cabai merah', 'Tepung beras', 'Garam', 'Air'
        ]);
        $this->addLangkah($r2, [
            'Rebus daging hingga empuk.', 'Potong daging kecil-kecil.', 'Tusuk menggunakan tusuk sate.',
            'Bakar hingga matang.', 'Haluskan seluruh bumbu.', 'Masak kuah hingga mengental.',
            'Siram sate dengan kuah.', 'Sajikan.'
        ]);

        // Resep 3: Rawon
        $r3 = Resep::create([
            'user_id' => $admin->id,
            'kategori_id' => $katSupKuah->id,
            'nama_resep' => 'Rawon',
            'deskripsi' => 'Rawon merupakan makanan khas Jawa Timur berupa sup daging sapi dengan kuah hitam yang berasal dari kluwek. Memiliki rasa gurih dengan aroma rempah yang khas.',
            'waktu_memasak' => 60,
            'porsi' => 4,
            'tingkat_kesulitan' => 'Sedang',
            'foto' => 'resep/rawon.jpg',
            'status' => 'approved',
            'asal_daerah' => 'Jawa Timur',
            'jenis_masakan' => 'Masakan Daerah',
            'section' => 'terbaru',
        ]);
        $this->addBahan($r3, [
            '500 gram daging sapi', 'Kluwek', 'Bawang merah', 'Bawang putih',
            'Kemiri', 'Ketumbar', 'Serai', 'Daun salam', 'Lengkuas', 'Garam', 'Merica'
        ]);
        $this->addLangkah($r3, [
            'Rebus daging hingga empuk.', 'Haluskan seluruh bumbu.', 'Tumis bumbu.',
            'Masukkan ke rebusan daging.', 'Tambahkan kluwek.', 'Masak hingga kuah pekat.',
            'Sajikan bersama telur asin dan tauge.'
        ]);

        // Resep 4: Ayam Bakar
        $r4 = Resep::create([
            'user_id' => $admin->id,
            'kategori_id' => $katMasakanBerat->id,
            'nama_resep' => 'Ayam Bakar',
            'deskripsi' => 'Ayam bakar merupakan hidangan ayam yang dimarinasi menggunakan bumbu rempah kemudian dibakar hingga menghasilkan aroma khas dengan cita rasa manis gurih.',
            'waktu_memasak' => 40,
            'porsi' => 4,
            'tingkat_kesulitan' => 'Mudah',
            'foto' => 'resep/ayam_bakar.jpg',
            'status' => 'approved',
            'asal_daerah' => 'Jawa Tengah',
            'jenis_masakan' => 'Masakan Daerah',
            'section' => 'terbaru',
        ]);
        $this->addBahan($r4, [
            '1 ekor ayam', 'Bawang merah', 'Bawang putih', 'Ketumbar', 'Kemiri',
            'Kecap manis', 'Garam', 'Gula merah', 'Air', 'Margarin'
        ]);
        $this->addLangkah($r4, [
            'Haluskan bumbu.', 'Rebus ayam bersama bumbu.', 'Diamkan hingga meresap.',
            'Olesi kecap.', 'Bakar hingga matang.', 'Olesi margarin.',
            'Bolak-balik hingga kecoklatan.', 'Sajikan bersama sambal.'
        ]);
    }

    private function addBahan($resep, $bahanList) {
        foreach ($bahanList as $b) {
            Bahan::create(['resep_id' => $resep->id, 'nama_bahan' => $b, 'jumlah' => '', 'satuan' => 'secukupnya']);
        }
    }

    private function addLangkah($resep, $langkahList) {
        foreach ($langkahList as $index => $l) {
            Langkah::create(['resep_id' => $resep->id, 'urutan' => $index + 1, 'deskripsi' => $l]);
        }
    }
}
