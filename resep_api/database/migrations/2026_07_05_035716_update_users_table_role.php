<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // Convert existing 'mahasiswa' to 'user' first, to avoid truncation errors.
        // Since 'user' is not yet in the ENUM, we might need to change it to VARCHAR first, then update, then change back to ENUM.
        DB::statement("ALTER TABLE users MODIFY COLUMN role VARCHAR(50)");
        DB::table('users')->where('role', 'mahasiswa')->update(['role' => 'user']);
        DB::statement("ALTER TABLE users MODIFY COLUMN role ENUM('admin', 'user') DEFAULT 'user'");
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        DB::statement("ALTER TABLE users MODIFY COLUMN role VARCHAR(50)");
        DB::table('users')->where('role', 'user')->update(['role' => 'mahasiswa']);
        DB::statement("ALTER TABLE users MODIFY COLUMN role ENUM('admin', 'mahasiswa') DEFAULT 'mahasiswa'");
    }
};
