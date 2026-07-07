<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\ResepRequest;
use App\Http\Resources\ResepResource;
use App\Models\Resep;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class ResepController extends Controller
{
    /**
     * Menampilkan seluruh resep
     */
    public function index()
    {
        try {
            $resep = Resep::with([
                'user:id,nama,foto',
                'kategori:id,nama_kategori',
                'bahan',
                'langkah' => fn($q) => $q->orderBy('urutan'),
                'komentar.user:id,nama,foto'
            ])
            ->where('status', 'approved')
            ->latest()
            ->get();

            return response()->json([
                'status'  => true,
                'message' => 'Data resep berhasil diambil',
                'data'    => ResepResource::collection($resep)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil data resep',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menampilkan resep milik user yang sedang login (Semua status)
     */
    public function saya()
    {
        try {
            $resep = Resep::with([
                'user:id,nama,foto',
                'kategori:id,nama_kategori',
                'bahan',
                'langkah' => fn($q) => $q->orderBy('urutan'),
                'komentar.user:id,nama,foto'
            ])
            ->where('user_id', auth()->id())
            ->latest()
            ->get();

            return response()->json([
                'status'  => true,
                'message' => 'Data resep saya berhasil diambil',
                'data'    => ResepResource::collection($resep)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil data resep saya',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menampilkan detail resep
     */
    public function show($id)
    {
        try {
            $resep = Resep::with([
                'user:id,nama,foto',
                'kategori:id,nama_kategori',
                'bahan',
                'langkah' => fn($q) => $q->orderBy('urutan'),
                'komentar.user:id,nama,foto'
            ])->find($id);

            if (!$resep) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep tidak ditemukan'
                ], 404);
            }

            return response()->json([
                'status'  => true,
                'message' => 'Detail resep berhasil diambil',
                'data'    => new ResepResource($resep)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil detail resep',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Menyimpan resep baru
     */
    public function store(ResepRequest $request)
    {
        try {
            DB::beginTransaction();

            $foto = null;
            if ($request->hasFile('foto')) {
                $foto = $request->file('foto')->store('resep', 'public');
            }

            $status = $request->status === 'draft' ? 'draft' : (auth()->user()->role === 'admin' ? 'approved' : 'pending');

            $resep = Resep::create([
                'user_id'          => auth()->id(),
                'kategori_id'      => $request->kategori_id,
                'nama_resep'       => $request->nama_resep,
                'asal_daerah'      => $request->asal_daerah,
                'jenis_masakan'    => $request->jenis_masakan,
                'porsi'            => $request->porsi ?? 1,
                'deskripsi'        => $request->deskripsi,
                'foto'             => $foto,
                'waktu_memasak'    => $request->waktu_memasak ?? '30 menit',
                'tingkat_kesulitan'=> $request->tingkat_kesulitan ?? 'Sedang',
                'status'           => $status,
                'section'          => 'biasa',
            ]);

            DB::commit();

            return response()->json([
                'status'  => true,
                'message' => 'Resep berhasil ditambahkan',
                'data'    => new ResepResource($resep->load(['user:id,nama,foto', 'kategori:id,nama_kategori']))
            ], 201);
        } catch (\Exception $e) {
            DB::rollBack();

            return response()->json([
                'status'  => false,
                'message' => 'Gagal menambahkan resep',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Update Resep
     */
    public function update(ResepRequest $request, $id)
    {
        try {
            $resep = Resep::find($id);

            if (!$resep) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep tidak ditemukan'
                ], 404);
            }

            if ($resep->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk mengubah resep ini'
                ], 403);
            }

            DB::beginTransaction();

            $foto = $resep->foto;
            if ($request->hasFile('foto')) {
                if ($resep->foto && Storage::disk('public')->exists($resep->foto)) {
                    Storage::disk('public')->delete($resep->foto);
                }
                $foto = $request->file('foto')->store('resep', 'public');
            }

            $status = $resep->status;
            if ($request->has('status')) {
                $status = $request->status === 'draft' ? 'draft' : (auth()->user()->role === 'admin' ? 'approved' : 'pending');
            }

            $resep->update([
                'kategori_id'      => $request->kategori_id ?? $resep->kategori_id,
                'nama_resep'       => $request->nama_resep ?? $resep->nama_resep,
                'asal_daerah'      => $request->asal_daerah ?? $resep->asal_daerah,
                'jenis_masakan'    => $request->jenis_masakan ?? $resep->jenis_masakan,
                'porsi'            => $request->porsi ?? $resep->porsi,
                'deskripsi'        => $request->deskripsi ?? $resep->deskripsi,
                'foto'             => $foto,
                'waktu_memasak'    => $request->waktu_memasak ?? $resep->waktu_memasak,
                'tingkat_kesulitan'=> $request->tingkat_kesulitan ?? $resep->tingkat_kesulitan,
                'status'           => $status,
            ]);

            DB::commit();

            return response()->json([
                'status'  => true,
                'message' => 'Resep berhasil diperbarui',
                'data'    => new ResepResource($resep->load(['user:id,nama,foto', 'kategori:id,nama_kategori', 'bahan', 'langkah']))
            ]);
        } catch (\Exception $e) {
            DB::rollBack();

            return response()->json([
                'status'  => false,
                'message' => 'Gagal memperbarui resep',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Hapus Resep
     */
    public function destroy($id)
    {
        try {
            $resep = Resep::find($id);

            if (!$resep) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep tidak ditemukan'
                ], 404);
            }

            if ($resep->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk menghapus resep ini'
                ], 403);
            }

            DB::beginTransaction();

            if ($resep->foto && Storage::disk('public')->exists($resep->foto)) {
                Storage::disk('public')->delete($resep->foto);
            }

            $resep->delete();

            DB::commit();

            return response()->json([
                'status'  => true,
                'message' => 'Resep berhasil dihapus'
            ]);
        } catch (\Exception $e) {
            DB::rollBack();

            return response()->json([
                'status'  => false,
                'message' => 'Gagal menghapus resep',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Resep Populer — Berdasarkan Rating Tertinggi
     */
    public function populer()
    {
        try {
            $resep = Resep::with([
                'user:id,nama,foto',
                'kategori:id,nama_kategori',
                'bahan',
                'langkah' => fn($q) => $q->orderBy('urutan'),
                'komentar.user:id,nama,foto'
            ])
            ->where('status', 'approved')
            ->where('section', 'populer')
            ->latest()
            ->take(10)
            ->get();

            return response()->json([
                'status'  => true,
                'message' => 'Resep populer berhasil diambil',
                'data'    => ResepResource::collection($resep)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil resep populer',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Resep Terbaru
     */
    public function terbaru()
    {
        try {
            $resep = Resep::with([
                'user:id,nama,foto',
                'kategori:id,nama_kategori',
                'bahan',
                'langkah' => fn($q) => $q->orderBy('urutan'),
                'komentar.user:id,nama,foto'
            ])
            ->where('status', 'approved')
            ->latest()
            ->take(10)
            ->get();

            return response()->json([
                'status'  => true,
                'message' => 'Resep terbaru berhasil diambil',
                'data'    => ResepResource::collection($resep)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil resep terbaru',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Pencarian Resep — GET /api/resep/search?keyword=rendang
     */
    public function search(Request $request)
    {
        try {
            $request->validate([
                'keyword' => 'required|string|min:1|max:100'
            ]);

            $keyword = $request->keyword;

            $resep = Resep::with([
                'user:id,nama,foto',
                'kategori:id,nama_kategori',
                'bahan',
                'langkah' => fn($q) => $q->orderBy('urutan'),
                'komentar.user:id,nama,foto'
            ])
            ->where(function ($q) use ($keyword) {
                $q->where('nama_resep', 'like', "%{$keyword}%")
                  ->orWhere('asal_daerah', 'like', "%{$keyword}%")
                  ->orWhere('deskripsi', 'like', "%{$keyword}%")
                  ->orWhereHas('kategori', function($qK) use ($keyword) {
                      $qK->where('nama_kategori', 'like', "%{$keyword}%");
                  })
                  ->orWhereHas('bahan', function($qB) use ($keyword) {
                      $qB->where('nama_bahan', 'like', "%{$keyword}%");
                  });
            })
            ->where('status', 'approved')
            ->latest()
            ->get();

            return response()->json([
                'status'  => true,
                'message' => 'Hasil pencarian resep',
                'keyword' => $keyword,
                'total'   => $resep->count(),
                'data'    => ResepResource::collection($resep)
            ]);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Keyword pencarian wajib diisi',
                'errors'  => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal melakukan pencarian',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Filter Resep — GET /api/resep/filter
     * Parameter: kategori, asal_daerah, tingkat_kesulitan, waktu_memasak, rating
     */
    public function filter(Request $request)
    {
        try {
            $query = Resep::with([
                'user:id,nama,foto',
                'kategori:id,nama_kategori',
                'bahan',
                'langkah' => fn($q) => $q->orderBy('urutan'),
                'komentar.user:id,nama,foto'
            ])->where('status', 'approved');

            // Filter berdasarkan keyword (jika ada pencarian gabungan)
            if ($request->filled('keyword')) {
                $keyword = $request->keyword;
                $query->where(function ($q) use ($keyword) {
                    $q->where('nama_resep', 'like', "%{$keyword}%")
                      ->orWhere('asal_daerah', 'like', "%{$keyword}%")
                      ->orWhere('deskripsi', 'like', "%{$keyword}%")
                      ->orWhereHas('kategori', function($qK) use ($keyword) {
                          $qK->where('nama_kategori', 'like', "%{$keyword}%");
                      })
                      ->orWhereHas('bahan', function($qB) use ($keyword) {
                          $qB->where('nama_bahan', 'like', "%{$keyword}%");
                      });
                });
            }

            // Filter berdasarkan kategori
            if ($request->filled('kategori')) {
                if (is_numeric($request->kategori)) {
                    $query->where('kategori_id', $request->kategori);
                } else {
                    $query->whereHas('kategori', function($qK) use ($request) {
                        $qK->where('nama_kategori', $request->kategori);
                    });
                }
            }

            // Filter berdasarkan asal_daerah
            if ($request->filled('asal_daerah')) {
                $query->where('asal_daerah', 'like', '%' . $request->asal_daerah . '%');
            }

            // Filter berdasarkan tingkat_kesulitan
            if ($request->filled('tingkat_kesulitan')) {
                $query->where('tingkat_kesulitan', $request->tingkat_kesulitan);
            }

            // Filter berdasarkan waktu_memasak
            if ($request->filled('waktu_memasak')) {
                $query->where('waktu_memasak', 'like', '%' . $request->waktu_memasak . '%');
            }

            $resep = $query->latest()->get();

            // Filter berdasarkan rating minimum (dilakukan setelah load data)
            if ($request->filled('rating')) {
                $minRating = (float) $request->rating;
                $resep = $resep->filter(function ($item) use ($minRating) {
                    $avg = $item->komentar->avg('rating') ?? 0;
                    return $avg >= $minRating;
                })->values();
            }

            return response()->json([
                'status'  => true,
                'message' => 'Hasil filter resep',
                'total'   => $resep->count(),
                'data'    => ResepResource::collection($resep)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal memfilter resep',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Mengambil daftar asal daerah beserta jumlah resepnya
     */
    public function daerah()
    {
        try {
            $daerah = Resep::select('asal_daerah', DB::raw('count(*) as count'))
                ->where('status', 'approved')
                ->groupBy('asal_daerah')
                ->orderBy('asal_daerah')
                ->get();
                
            return response()->json([
                'status'  => true,
                'message' => 'Daftar daerah berhasil diambil',
                'data'    => $daerah
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil data daerah',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Mempublikasikan resep dari draft ke pending
     */
    public function publish($id)
    {
        try {
            $resep = Resep::find($id);
            if (!$resep) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Resep tidak ditemukan'
                ], 404);
            }

            if ($resep->user_id !== auth()->id() && auth()->user()->role !== 'admin') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Anda tidak memiliki hak akses untuk mempublikasikan resep ini'
                ], 403);
            }

            $resep->update([
                'status' => auth()->user()->role === 'admin' ? 'approved' : 'pending'
            ]);

            return response()->json([
                'status'  => true,
                'message' => 'Resep berhasil diajukan untuk divalidasi',
                'data'    => new ResepResource($resep)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mempublikasikan resep',
                'error'   => $e->getMessage()
            ], 500);
        }
    }
}