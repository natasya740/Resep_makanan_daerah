<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Favorit;
use App\Models\Resep;
use App\Http\Resources\FavoritResource;
use Illuminate\Http\Request;

class FavoritController extends Controller
{
    /**
     * Menampilkan daftar resep favorit user yang login
     * GET /api/favorit
     */
    public function index()
    {
        try {
            $favorits = Favorit::with([
                'resep.user:id,nama,foto',
                'resep.kategori:id,nama_kategori'
            ])
            ->where('user_id', auth()->id())
            ->latest()
            ->get();

            return response()->json([
                'status'  => true,
                'message' => 'Data resep favorit berhasil diambil',
                'total'   => $favorits->count(),
                'data'    => FavoritResource::collection($favorits)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil daftar favorit',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menambahkan resep ke daftar favorit
     * POST /api/favorit
     */
    public function store(Request $request)
    {
        try {
            $request->validate([
                'resep_id' => 'required|exists:resep,id'
            ], [
                'resep_id.required' => 'ID Resep wajib diisi.',
                'resep_id.exists'   => 'Resep tidak ditemukan.',
            ]);

            $exists = Favorit::where('user_id', auth()->id())
                ->where('resep_id', $request->resep_id)
                ->exists();

            if ($exists) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep sudah ada di daftar favorit'
                ], 409);
            }

            $favorit = Favorit::create([
                'user_id'  => auth()->id(),
                'resep_id' => $request->resep_id
            ]);

            return response()->json([
                'status'  => true,
                'message' => 'Resep berhasil ditambahkan ke favorit',
                'data'    => new FavoritResource($favorit->load(['resep.user:id,nama,foto', 'resep.kategori:id,nama_kategori']))
            ], 201);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Validasi gagal',
                'errors'  => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal menambahkan ke favorit',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menghapus resep dari daftar favorit
     * DELETE /api/favorit/{id}
     * id = resep_id
     */
    public function destroy($resepId)
    {
        try {
            $favorit = Favorit::where('user_id', auth()->id())
                ->where('resep_id', $resepId)
                ->first();

            if (!$favorit) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep tidak ditemukan dalam daftar favorit'
                ], 404);
            }

            $favorit->delete();

            return response()->json([
                'status'  => true,
                'message' => 'Resep berhasil dihapus dari favorit'
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal menghapus dari favorit',
                'error'   => $e->getMessage()
            ], 500);
        }
    }
}
