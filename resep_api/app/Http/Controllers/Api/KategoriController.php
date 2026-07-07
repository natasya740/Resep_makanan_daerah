<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\KategoriRequest;
use App\Http\Resources\KategoriResource;
use App\Models\Kategori;

class KategoriController extends Controller
{
    /**
     * Menampilkan semua kategori
     */
    public function index()
    {
        $kategori = Kategori::withCount('resep')->orderBy('nama_kategori')->get();

        return response()->json([
            'status' => true,
            'message' => 'Data kategori berhasil diambil',
            'data' => KategoriResource::collection($kategori)
        ]);
    }

    /**
     * Menyimpan kategori baru
     */
    public function store(KategoriRequest $request)
    {
        $kategori = Kategori::create([
            'nama_kategori' => $request->nama_kategori
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Kategori berhasil ditambahkan',
            'data' => new KategoriResource($kategori)
        ], 201);
    }

    /**
     * Update kategori
     */
    public function update(KategoriRequest $request, $id)
    {
        $kategori = Kategori::find($id);

        if (!$kategori) {
            return response()->json([
                'status' => false,
                'message' => 'Kategori tidak ditemukan'
            ], 404);
        }

        $kategori->update([
            'nama_kategori' => $request->nama_kategori
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Kategori berhasil diupdate',
            'data' => new KategoriResource($kategori)
        ]);
    }

    /**
     * Hapus kategori
     */
    public function destroy($id)
    {
        $kategori = Kategori::find($id);

        if (!$kategori) {
            return response()->json([
                'status' => false,
                'message' => 'Kategori tidak ditemukan'
            ], 404);
        }

        $kategori->delete();

        return response()->json([
            'status' => true,
            'message' => 'Kategori berhasil dihapus'
        ]);
    }
}