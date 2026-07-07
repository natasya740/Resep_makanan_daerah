<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\BahanRequest;
use App\Http\Resources\BahanResource;
use App\Models\Bahan;
use App\Models\Resep;

class BahanController extends Controller
{
    /**
     * Menampilkan semua bahan berdasarkan resep
     * GET /api/bahan/{resep} atau GET /api/resep/{resep_id}/bahan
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

            $bahan = Bahan::where('resep_id', $resepId)->get();

            return response()->json([
                'status'  => true,
                'message' => 'Daftar bahan resep berhasil diambil',
                'data'    => BahanResource::collection($bahan)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil daftar bahan',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menambah bahan
     * POST /api/bahan
     */
    public function store(BahanRequest $request)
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
                    'message' => 'Anda tidak memiliki hak akses untuk mengelola bahan pada resep ini'
                ], 403);
            }

            $bahan = Bahan::create([
                'resep_id'   => $request->resep_id,
                'nama_bahan' => $request->nama_bahan,
                'jumlah'     => $request->jumlah,
                'satuan'     => $request->satuan
            ]);

            return response()->json([
                'status'  => true,
                'message' => 'Bahan berhasil ditambahkan',
                'data'    => new BahanResource($bahan)
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal menambahkan bahan',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Update bahan
     * PUT /api/bahan/{id}
     */
    public function update(BahanRequest $request, $id)
    {
        try {
            $bahan = Bahan::find($id);

            if (!$bahan) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Bahan tidak ditemukan'
                ], 404);
            }

            $resep = Resep::find($bahan->resep_id);

            if ($resep && $resep->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk mengelola bahan pada resep ini'
                ], 403);
            }

            $bahan->update([
                'nama_bahan' => $request->nama_bahan,
                'jumlah'     => $request->jumlah,
                'satuan'     => $request->satuan
            ]);

            return response()->json([
                'status'  => true,
                'message' => 'Bahan berhasil diperbarui',
                'data'    => new BahanResource($bahan)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal memperbarui bahan',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Hapus bahan
     * DELETE /api/bahan/{id}
     */
    public function destroy($id)
    {
        try {
            $bahan = Bahan::find($id);

            if (!$bahan) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Bahan tidak ditemukan'
                ], 404);
            }

            $resep = Resep::find($bahan->resep_id);

            if ($resep && $resep->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk mengelola bahan pada resep ini'
                ], 403);
            }

            $bahan->delete();

            return response()->json([
                'status'  => true,
                'message' => 'Bahan berhasil dihapus'
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal menghapus bahan',
                'error'   => $e->getMessage()
            ], 500);
        }
    }
}