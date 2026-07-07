<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\User;

class AdminSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@resepnusantara.com'],
            [
                'nama' => 'Administrator',

            'email' => 'admin@resepnusantara.com',

            'password' => Hash::make('admin123'),

            'role' => 'admin',

            'status' => 'aktif',

            'foto' => null

        ]);
    }
}