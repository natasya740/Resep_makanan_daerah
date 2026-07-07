<?php
require __DIR__.'/vendor/autoload.php';
$app = require_once __DIR__.'/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\Resep;
use Illuminate\Support\Facades\DB;

// Hapus data bahan dan langkah yang lama
DB::table('bahan')->truncate();
DB::table('langkah')->truncate();
DB::table('komentar')->truncate();

// ========================================
// DATA BAHAN
// ========================================
$bahanData = [
    // Rendang (id=1)
    1 => [
        ['nama_bahan' => '500 gram daging sapi', 'jumlah' => '500', 'satuan' => 'gram'],
        ['nama_bahan' => '400 ml santan kental', 'jumlah' => '400', 'satuan' => 'ml'],
        ['nama_bahan' => '10 cabai merah besar', 'jumlah' => '10', 'satuan' => 'buah'],
        ['nama_bahan' => '5 cabai merah keriting', 'jumlah' => '5', 'satuan' => 'buah'],
        ['nama_bahan' => '6 siung bawang merah', 'jumlah' => '6', 'satuan' => 'siung'],
        ['nama_bahan' => '3 siung bawang putih', 'jumlah' => '3', 'satuan' => 'siung'],
        ['nama_bahan' => '2 cm lengkuas', 'jumlah' => '2', 'satuan' => 'cm'],
        ['nama_bahan' => '2 batang serai (geprek)', 'jumlah' => '2', 'satuan' => 'batang'],
        ['nama_bahan' => '3 lembar daun jeruk', 'jumlah' => '3', 'satuan' => 'lembar'],
        ['nama_bahan' => 'Garam dan gula secukupnya', 'jumlah' => '1', 'satuan' => 'secukupnya'],
    ],
    // Sate Padang (id=2)
    2 => [
        ['nama_bahan' => '500 gram daging sapi (lidah/jerohan)', 'jumlah' => '500', 'satuan' => 'gram'],
        ['nama_bahan' => '3 sendok makan tepung beras', 'jumlah' => '3', 'satuan' => 'sdm'],
        ['nama_bahan' => '5 cabai merah', 'jumlah' => '5', 'satuan' => 'buah'],
        ['nama_bahan' => '4 siung bawang merah', 'jumlah' => '4', 'satuan' => 'siung'],
        ['nama_bahan' => '3 siung bawang putih', 'jumlah' => '3', 'satuan' => 'siung'],
        ['nama_bahan' => '1 cm jahe', 'jumlah' => '1', 'satuan' => 'cm'],
        ['nama_bahan' => 'Kunyit secukupnya', 'jumlah' => '1', 'satuan' => 'secukupnya'],
        ['nama_bahan' => 'Garam dan kaldu sapi', 'jumlah' => '1', 'satuan' => 'secukupnya'],
        ['nama_bahan' => 'Kecap manis secukupnya', 'jumlah' => '1', 'satuan' => 'secukupnya'],
        ['nama_bahan' => 'Tusuk sate secukupnya', 'jumlah' => '1', 'satuan' => 'batang'],
    ],
    // Rawon (id=3)
    3 => [
        ['nama_bahan' => '500 gram daging sapi', 'jumlah' => '500', 'satuan' => 'gram'],
        ['nama_bahan' => '5 buah kluwek (diambil isinya)', 'jumlah' => '5', 'satuan' => 'buah'],
        ['nama_bahan' => '5 siung bawang merah', 'jumlah' => '5', 'satuan' => 'siung'],
        ['nama_bahan' => '3 siung bawang putih', 'jumlah' => '3', 'satuan' => 'siung'],
        ['nama_bahan' => '2 cm lengkuas', 'jumlah' => '2', 'satuan' => 'cm'],
        ['nama_bahan' => '2 batang serai', 'jumlah' => '2', 'satuan' => 'batang'],
        ['nama_bahan' => '1 cm kunyit', 'jumlah' => '1', 'satuan' => 'cm'],
        ['nama_bahan' => '2 lembar daun salam', 'jumlah' => '2', 'satuan' => 'lembar'],
        ['nama_bahan' => 'Taoge pendek secukupnya', 'jumlah' => '1', 'satuan' => 'secukupnya'],
        ['nama_bahan' => 'Garam, gula, dan lada', 'jumlah' => '1', 'satuan' => 'secukupnya'],
    ],
    // Ayam Bakar (id=4)
    4 => [
        ['nama_bahan' => '1 ekor ayam (potong 8)', 'jumlah' => '1', 'satuan' => 'ekor'],
        ['nama_bahan' => '4 sendok makan kecap manis', 'jumlah' => '4', 'satuan' => 'sdm'],
        ['nama_bahan' => '5 siung bawang merah', 'jumlah' => '5', 'satuan' => 'siung'],
        ['nama_bahan' => '3 siung bawang putih', 'jumlah' => '3', 'satuan' => 'siung'],
        ['nama_bahan' => '2 cm jahe', 'jumlah' => '2', 'satuan' => 'cm'],
        ['nama_bahan' => '1 batang serai', 'jumlah' => '1', 'satuan' => 'batang'],
        ['nama_bahan' => '2 lembar daun salam', 'jumlah' => '2', 'satuan' => 'lembar'],
        ['nama_bahan' => 'Minyak goreng secukupnya', 'jumlah' => '1', 'satuan' => 'secukupnya'],
        ['nama_bahan' => 'Garam dan lada', 'jumlah' => '1', 'satuan' => 'secukupnya'],
    ],
];

// ========================================
// DATA LANGKAH
// ========================================
$langkahData = [
    // Rendang (id=1)
    1 => [
        ['urutan' => 1, 'deskripsi' => 'Haluskan semua bumbu: cabai, bawang merah, bawang putih, lengkuas menggunakan blender atau ulekan.'],
        ['urutan' => 2, 'deskripsi' => 'Panaskan minyak dalam wajan, tumis bumbu halus bersama serai dan daun jeruk hingga harum dan matang.'],
        ['urutan' => 3, 'deskripsi' => 'Masukkan potongan daging sapi, aduk rata dengan bumbu hingga berubah warna.'],
        ['urutan' => 4, 'deskripsi' => 'Tuangkan santan kental, aduk perlahan agar santan tidak pecah. Masak dengan api sedang.'],
        ['urutan' => 5, 'deskripsi' => 'Tambahkan garam dan gula sesuai selera. Terus aduk sesekali agar tidak gosong.'],
        ['urutan' => 6, 'deskripsi' => 'Masak hingga kuah menyusut dan mengering. Rendang siap disajikan dengan nasi putih hangat.'],
    ],
    // Sate Padang (id=2)
    2 => [
        ['urutan' => 1, 'deskripsi' => 'Rebus daging sapi/lidah dengan bumbu rempah (serai, jahe, kunyit) hingga empuk. Angkat dan potong dadu.'],
        ['urutan' => 2, 'deskripsi' => 'Tusuk potongan daging ke tusuk sate, bakar di atas bara api sambil dioles kecap manis.'],
        ['urutan' => 3, 'deskripsi' => 'Untuk kuah sate padang: haluskan bumbu (cabai, bawang, jahe), tumis hingga harum.'],
        ['urutan' => 4, 'deskripsi' => 'Tambahkan air kaldu rebusan daging ke dalam bumbu tumis. Masak hingga mendidih.'],
        ['urutan' => 5, 'deskripsi' => 'Larutkan tepung beras dengan sedikit air, masukkan ke kuah sambil diaduk agar mengental.'],
        ['urutan' => 6, 'deskripsi' => 'Sajikan sate yang sudah dibakar dengan disiram kuah sate Padang yang kental di atasnya.'],
    ],
    // Rawon (id=3)
    3 => [
        ['urutan' => 1, 'deskripsi' => 'Rebus daging sapi dengan air hingga mendidih. Buang air pertama, lalu rebus kembali dengan air bersih.'],
        ['urutan' => 2, 'deskripsi' => 'Haluskan bumbu: bawang merah, bawang putih, kluwek, kunyit, lengkuas, dan serai.'],
        ['urutan' => 3, 'deskripsi' => 'Tumis bumbu halus hingga harum dan matang. Masukkan daun salam dan daun jeruk.'],
        ['urutan' => 4, 'deskripsi' => 'Masukkan tumisan bumbu ke dalam rebusan daging. Aduk rata dan masak dengan api kecil.'],
        ['urutan' => 5, 'deskripsi' => 'Tambahkan garam, gula, dan lada sesuai selera. Masak hingga daging benar-benar empuk.'],
        ['urutan' => 6, 'deskripsi' => 'Sajikan rawon dalam mangkuk, tambahkan taoge, telur asin, dan kerupuk sebagai pelengkap.'],
    ],
    // Ayam Bakar (id=4)
    4 => [
        ['urutan' => 1, 'deskripsi' => 'Cuci bersih ayam yang sudah dipotong. Lumuri dengan garam, lada, dan perasan jeruk nipis. Diamkan 15 menit.'],
        ['urutan' => 2, 'deskripsi' => 'Haluskan bumbu: bawang merah, bawang putih, dan jahe.'],
        ['urutan' => 3, 'deskripsi' => 'Tumis bumbu halus bersama serai dan daun salam hingga harum. Tambahkan kecap manis.'],
        ['urutan' => 4, 'deskripsi' => 'Masukkan ayam ke dalam tumisan bumbu. Aduk rata, masak hingga bumbu meresap dan ayam setengah matang.'],
        ['urutan' => 5, 'deskripsi' => 'Bakar ayam di atas panggangan sambil dioles sisa bumbu dan kecap manis secara berkala.'],
        ['urutan' => 6, 'deskripsi' => 'Bakar hingga ayam matang, berwarna kecoklatan, dan harum. Sajikan dengan lalapan segar dan sambal.'],
    ],
];

// ========================================
// DATA KOMENTAR (RATING) - agar Populer berbeda
// ========================================
// Rendang dan Sate Padang diberi rating tinggi (populer)
// Rawon dan Ayam Bakar diberi rating lebih rendah (terbaru berdasarkan created_at)
$komentarData = [
    // Rendang - rating tinggi
    1 => [
        ['user_id' => 1, 'komentar' => 'Sangat enak dan autentik!', 'rating' => 5],
        ['user_id' => 1, 'komentar' => 'Resep terbaik rendang yang pernah saya coba.', 'rating' => 5],
    ],
    // Sate Padang - rating tinggi
    2 => [
        ['user_id' => 1, 'komentar' => 'Bumbu kuah sate padangnya kental dan lezat!', 'rating' => 4],
        ['user_id' => 1, 'komentar' => 'Persis seperti sate padang asli!', 'rating' => 5],
    ],
    // Rawon dan Ayam Bakar - tanpa komentar (rating 0, akan muncul di terbaru)
];

// Insert bahan
foreach ($bahanData as $resepId => $bahans) {
    foreach ($bahans as $bahan) {
        DB::table('bahan')->insert([
            'resep_id' => $resepId,
            'nama_bahan' => $bahan['nama_bahan'],
            'jumlah' => $bahan['jumlah'],
            'satuan' => $bahan['satuan'],
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
echo "Bahan berhasil diinsert.\n";

// Insert langkah
foreach ($langkahData as $resepId => $langkahs) {
    foreach ($langkahs as $langkah) {
        DB::table('langkah')->insert([
            'resep_id' => $resepId,
            'urutan' => $langkah['urutan'],
            'deskripsi' => $langkah['deskripsi'],
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
echo "Langkah berhasil diinsert.\n";

// Insert komentar
foreach ($komentarData as $resepId => $komentars) {
    foreach ($komentars as $komentar) {
        DB::table('komentar')->insert([
            'resep_id' => $resepId,
            'user_id' => $komentar['user_id'],
            'komentar' => $komentar['komentar'],
            'rating' => $komentar['rating'],
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
echo "Komentar berhasil diinsert.\n";
echo "SELESAI! Semua data telah ditambahkan.\n";
