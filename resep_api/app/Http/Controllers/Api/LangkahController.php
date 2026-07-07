<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\LangkahRequest;
use App\Http\Resources\LangkahResource;
use App\Models\Langkah;
use App\Models\Resep;

class LangkahController extends Controller
{
    /**
     * Menampilkan langkah memasak berdasarkan resep (urut)
     * GET /api/langkah/{resep} atau GET /api/resep/{resep_id}/langkah
     */
    public function index($resepId)
    {
        try {
            $resep = Resep::find($resepId);

            if (!$resep) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep tidak ditemukan'
                ], 404);
            }

            $langkah = Langkah::where('resep_id', $resepId)
                ->orderBy('urutan', 'asc')
                ->get();

            return response()->json([
                'status'  => true,
                'message' => 'Daftar langkah memasak berhasil diambil',
                'data'    => LangkahResource::collection($langkah)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil daftar langkah',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menambah langkah memasak
     * POST /api/langkah
     */
    public function store(LangkahRequest $request)
    {
        try {
            $resep = Resep::find($request->resep_id);

            if (!$resep) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep tidak ditemukan'
                ], 404);
            }

            if ($resep->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk mengelola langkah pada resep ini'
                ], 403);
            }

            $langkah = Langkah::create([
                'resep_id'  => $request->resep_id,
                'urutan'    => $request->urutan,
                'deskripsi' => $request->deskripsi
            ]);

            return response()->json([
                'status'  => true,
                'message' => 'Langkah memasak berhasil ditambahkan',
                'data'    => new LangkahResource($langkah)
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal menambahkan langkah memasak',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Update langkah memasak
     * PUT /api/langkah/{id}
     */
    public function update(LangkahRequest $request, $id)
    {
        try {
            $langkah = Langkah::find($id);

            if (!$langkah) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Langkah memasak tidak ditemukan'
                ], 404);
            }

            $resep = Resep::find($langkah->resep_id);

            if ($resep && $resep->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk mengelola langkah pada resep ini'
                ], 403);
            }

            $langkah->update([
                'urutan'    => $request->urutan,
                'deskripsi' => $request->deskripsi
            ]);

            return response()->json([
                'status'  => true,
                'message' => 'Langkah memasak berhasil diperbarui',
                'data'    => new LangkahResource($langkah)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal memperbarui langkah memasak',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Hapus langkah memasak
     * DELETE /api/langkah/{id}
     */
    public function destroy($id)
    {
        try {
            $langkah = Langkah::find($id);

            if (!$langkah) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Langkah memasak tidak ditemukan'
                ], 404);
            }

            $resep = Resep::find($langkah->resep_id);

            if ($resep && $resep->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk mengelola langkah pada resep ini'
                ], 403);
            }

            $langkah->delete();

            return response()->json([
                'status'  => true,
                'message' => 'Langkah memasak berhasil dihapus'
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal menghapus langkah memasak',
                'error'   => $e->getMessage()
            ], 500);
        }
    }
}
