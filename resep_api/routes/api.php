<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ResepController;
use App\Http\Controllers\Api\KategoriController;
use App\Http\Controllers\Api\BahanController;
use App\Http\Controllers\Api\LangkahController;
use App\Http\Controllers\Api\FavoritController;
use App\Http\Controllers\Api\KomentarController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\Admin\DashboardController;
use App\Http\Controllers\Api\Admin\UserController;
use App\Http\Controllers\Api\Admin\ResepController as AdminResepController;

/*
|--------------------------------------------------------------------------
| API Routes — resep_api (Backend for Flutter)
|--------------------------------------------------------------------------
*/

// Proxy image route to bypass CORS on Flutter Web
Route::get('/file/{path}', function ($path) {
    $filePath = public_path('uploads/' . $path);
    if (!file_exists($filePath)) {
        abort(404);
    }
    return response()->file($filePath, [
        'Access-Control-Allow-Origin' => '*'
    ]);
})->where('path', '.*');

// ==========================================
// 1. Authentication (Public)
// ==========================================
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login',    [AuthController::class, 'login']);

// ==========================================
// 2. Public Endpoints (No Auth Required)
// ==========================================

// Resep — Beranda Flutter
Route::get('/resep/populer', [ResepController::class, 'populer']);
Route::get('/resep/terbaru', [ResepController::class, 'terbaru']);
Route::get('/resep/search',  [ResepController::class, 'search']);
Route::get('/resep/filter',  [ResepController::class, 'filter']);

// Resep — CRUD (Index & Detail)
Route::get('/resep',      [ResepController::class, 'index']);
Route::get('/resep/{id}', [ResepController::class, 'show'])->where('id', '[0-9]+');

// Daerah (Public)
Route::get('/daerah', [ResepController::class, 'daerah']);

// Kategori (Public)
Route::get('/kategori', [KategoriController::class, 'index']);

// Komentar (Public — Lihat komentar resep)
Route::get('/komentar/{resep}', [KomentarController::class, 'index']);

// ==========================================
// 3. Authenticated Endpoints (auth:sanctum)
// ==========================================
Route::middleware('auth:sanctum')->group(function () {

    // Auth
    Route::post('/logout', [AuthController::class, 'logout']);

    // ======================================
    // Profile
    // ======================================
    Route::get('/profile',                [ProfileController::class, 'show']);
    Route::put('/profile',                [ProfileController::class, 'update']);
    Route::post('/profile/upload-photo',  [ProfileController::class, 'updateFoto']);
    Route::post('/profile/foto',          [ProfileController::class, 'updateFoto']);   // alias lama
    Route::put('/profile/change-password',[ProfileController::class, 'updatePassword']);
    Route::put('/profile/password',       [ProfileController::class, 'updatePassword']); // alias lama

    // ======================================
    // Resep (CRUD — Auth)
    // ======================================
    Route::get('/resep/saya',   [ResepController::class, 'saya']);
    Route::post('/resep',       [ResepController::class, 'store']);
    Route::post('/resep/publish/{id}', [ResepController::class, 'publish']);
    Route::put('/resep/{id}',   [ResepController::class, 'update']);
    Route::delete('/resep/{id}',[ResepController::class, 'destroy']);

    // ======================================
    // Kategori (CRUD — Auth)
    // ======================================
    Route::post('/kategori',        [KategoriController::class, 'store']);
    Route::put('/kategori/{id}',    [KategoriController::class, 'update']);
    Route::delete('/kategori/{id}', [KategoriController::class, 'destroy']);

    // ======================================
    // Bahan
    // ======================================
    Route::get('/bahan/{resep}',          [BahanController::class, 'index']);
    Route::get('/resep/{resep}/bahan',    [BahanController::class, 'index']); // alias lama
    Route::post('/bahan',                 [BahanController::class, 'store']);
    Route::put('/bahan/{id}',             [BahanController::class, 'update']);
    Route::delete('/bahan/{id}',          [BahanController::class, 'destroy']);

    // ======================================
    // Langkah
    // ======================================
    Route::get('/langkah/{resep}',        [LangkahController::class, 'index']);
    Route::get('/resep/{resep}/langkah',  [LangkahController::class, 'index']); // alias lama
    Route::post('/langkah',               [LangkahController::class, 'store']);
    Route::put('/langkah/{id}',           [LangkahController::class, 'update']);
    Route::delete('/langkah/{id}',        [LangkahController::class, 'destroy']);

    // ======================================
    // Favorit
    // ======================================
    Route::get('/favorit',          [FavoritController::class, 'index']);
    Route::post('/favorit',         [FavoritController::class, 'store']);
    Route::delete('/favorit/{id}',  [FavoritController::class, 'destroy']);

    // ======================================
    // Komentar
    // ======================================
    Route::post('/komentar',        [KomentarController::class, 'store']);
    Route::delete('/komentar/{id}', [KomentarController::class, 'destroy']);

    // ======================================
    // Admin Endpoints (Middleware: admin)
    // ======================================
    Route::middleware('admin')->prefix('admin')->group(function () {
        Route::get('/dashboard',           [DashboardController::class, 'index']);
        
        // Users
        Route::get('/users',               [UserController::class, 'index']);
        Route::put('/users/{id}/status',   [UserController::class, 'updateStatus']);
        Route::delete('/users/{id}',       [UserController::class, 'destroy']);
        
        // Resep CRUD (Admin)
        Route::post('/resep',              [AdminResepController::class, 'store']);
        Route::put('/resep/{id}',          [AdminResepController::class, 'update']);
        Route::delete('/resep/{id}',       [AdminResepController::class, 'destroy']);
        
        // Resep Validation
        Route::get('/resep',               [AdminResepController::class, 'index']);
        Route::get('/resep/pending',       [AdminResepController::class, 'getPending']);
        Route::put('/resep/{id}/status',   [AdminResepController::class, 'updateStatus']);
        Route::put('/resep/{id}/section',  [AdminResepController::class, 'updateSection']);
    });
});