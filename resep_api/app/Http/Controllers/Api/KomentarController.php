<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\KomentarRequest;
use App\Http\Resources\KomentarResource;
use App\Models\Komentar;
use App\Models\Resep;

class KomentarController extends Controller
{
    /**
     * Menampilkan komentar berdasarkan resep (Public)
     * GET /api/komentar/{resep}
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

            $komentar = Komentar::with('user:id,nama,foto')
                ->where('resep_id', $resepId)
                ->latest()
                ->get();

            $rataRating = round($komentar->avg('rating'), 1);

            return response()->json([
                'status'       => true,
                'message'      => 'Data komentar berhasil diambil',
                'rata_rating'  => $rataRating ?? 0,
                'total'        => $komentar->count(),
                'data'         => KomentarResource::collection($komentar)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil data komentar',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menyimpan komentar baru (Auth)
     * POST /api/komentar
     */
    public function store(KomentarRequest $request)
    {
        try {
            if (empty($request->rating) && empty($request->komentar)) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Silakan isi rating atau komentar terlebih dahulu.'
                ], 422);
            }

            $resep = Resep::find($request->resep_id);

            if (!$resep) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep tidak ditemukan'
                ], 404);
            }

            $komentar = Komentar::create([
                'user_id'  => auth()->id(),
                'resep_id' => $request->resep_id,
                'komentar' => $request->komentar,
                'rating'   => $request->rating,
            ]);

            return response()->json([
                'status'  => true,
                'message' => 'Komentar berhasil ditambahkan',
                'data'    => new KomentarResource($komentar->load('user:id,nama,foto'))
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal menambahkan komentar',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menghapus komentar (Auth - Owner atau Admin)
     * DELETE /api/komentar/{id}
     */
    public function destroy($id)
    {
        try {
            $komentar = Komentar::find($id);

            if (!$komentar) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Komentar tidak ditemukan'
                ], 404);
            }

            if ($komentar->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk menghapus komentar ini'
                ], 403);
            }

            $komentar->delete();

            return response()->json([
                'status'  => true,
                'message' => 'Komentar berhasil dihapus'
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal menghapus komentar',
                'error'   => $e->getMessage()
            ], 500);
        }
    }
}
