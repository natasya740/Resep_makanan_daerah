<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\ResepResource;
use App\Models\Resep;
use App\Models\Bahan;
use App\Models\Langkah;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class ResepController extends Controller
{
    /**
     * Menampilkan semua resep yang berstatus pending (dari pengguna)
     */
    public function getPending()
    {
        $reseps = Resep::with(['user', 'kategori'])
            ->where('status', 'pending')
            ->latest()
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Daftar resep pending',
            'data' => ResepResource::collection($reseps)
        ]);
    }

    /**
     * Menampilkan semua resep berdasarkan status
     */
    public function index(Request $request)
    {
        $status = $request->query('status', 'pending');
        
        $reseps = Resep::with(['user', 'kategori'])
            ->where('status', $status)
            ->latest()
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Daftar resep',
            'data' => ResepResource::collection($reseps)
        ]);
    }

    /**
     * Admin membuat resep baru — langsung approved
     */
    public function store(Request $request)
    {
        $request->validate([
            'nama_resep'        => 'required|string|max:255',
            'asal_daerah'       => 'required|string|max:100',
            'kategori_id'       => 'required|exists:kategori,id',
            'jenis_masakan'     => 'nullable|string|max:100',
            'section'           => 'required|in:populer,terbaru',
            'deskripsi'         => 'required|string',
            'waktu_memasak'     => 'required|string|max:100',
            'porsi'             => 'nullable|string|max:50',
            'tingkat_kesulitan' => 'required|in:Mudah,Sedang,Sulit',
            'foto'              => 'nullable|image|mimes:jpg,jpeg,png|max:5120',
            'bahan'             => 'required|array|min:1',
            'bahan.*'           => 'required|string',
            'langkah'           => 'required|array|min:1',
            'langkah.*'         => 'required|string',
        ]);

        try {
            DB::beginTransaction();

            $foto = null;
            if ($request->hasFile('foto')) {
                $foto = $request->file('foto')->store('resep', 'public');
            }

            $resep = Resep::create([
                'user_id'           => auth()->id(),
                'kategori_id'       => $request->kategori_id,
                'nama_resep'        => $request->nama_resep,
                'asal_daerah'       => $request->asal_daerah,
                'jenis_masakan'     => $request->jenis_masakan,
                'deskripsi'         => $request->deskripsi,
                'foto'              => $foto,
                'waktu_memasak'     => $request->waktu_memasak,
                'porsi'             => $request->porsi,
                'tingkat_kesulitan' => $request->tingkat_kesulitan,
                'status'            => 'approved', // Admin = langsung approved
                'section'           => $request->section,
            ]);

            // Simpan bahan
            foreach ($request->bahan as $namaBahan) {
                Bahan::create([
                    'resep_id'   => $resep->id,
                    'nama_bahan' => $namaBahan,
                ]);
            }

            // Simpan langkah
            foreach ($request->langkah as $index => $deskripsiLangkah) {
                Langkah::create([
                    'resep_id'  => $resep->id,
                    'urutan'    => $index + 1,
                    'deskripsi' => $deskripsiLangkah,
                ]);
            }

            DB::commit();

            return response()->json([
                'status'  => true,
                'message' => 'Resep berhasil ditambahkan oleh admin',
                'data'    => new ResepResource($resep->load(['user', 'kategori', 'bahan', 'langkah']))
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
     * Admin mengupdate resep
     */
    public function update(Request $request, $id)
    {
        $request->validate([
            'nama_resep'        => 'sometimes|required|string|max:255',
            'asal_daerah'       => 'sometimes|required|string|max:100',
            'kategori_id'       => 'sometimes|required|exists:kategori,id',
            'jenis_masakan'     => 'nullable|string|max:100',
            'section'           => 'sometimes|required|in:populer,terbaru',
            'deskripsi'         => 'sometimes|required|string',
            'waktu_memasak'     => 'sometimes|required|string|max:100',
            'porsi'             => 'nullable|string|max:50',
            'tingkat_kesulitan' => 'sometimes|required|in:Mudah,Sedang,Sulit',
            'foto'              => 'nullable|image|mimes:jpg,jpeg,png|max:5120',
            'bahan'             => 'sometimes|required|array|min:1',
            'bahan.*'           => 'required|string',
            'langkah'           => 'sometimes|required|array|min:1',
            'langkah.*'         => 'required|string',
        ]);

        $resep = Resep::find($id);

        if (!$resep) {
            return response()->json([
                'status' => false,
                'message' => 'Resep tidak ditemukan'
            ], 404);
        }

        try {
            DB::beginTransaction();

            $foto = $resep->foto;
            if ($request->hasFile('foto')) {
                if ($resep->foto && Storage::disk('public')->exists($resep->foto)) {
                    Storage::disk('public')->delete($resep->foto);
                }
                $foto = $request->file('foto')->store('resep', 'public');
            }

            $resep->update([
                'kategori_id'       => $request->kategori_id ?? $resep->kategori_id,
                'nama_resep'        => $request->nama_resep ?? $resep->nama_resep,
                'asal_daerah'       => $request->asal_daerah ?? $resep->asal_daerah,
                'jenis_masakan'     => $request->jenis_masakan ?? $resep->jenis_masakan,
                'deskripsi'         => $request->deskripsi ?? $resep->deskripsi,
                'foto'              => $foto,
                'waktu_memasak'     => $request->waktu_memasak ?? $resep->waktu_memasak,
                'porsi'             => $request->porsi ?? $resep->porsi,
                'tingkat_kesulitan' => $request->tingkat_kesulitan ?? $resep->tingkat_kesulitan,
                'section'           => $request->section ?? $resep->section,
            ]);

            // Update bahan jika dikirim
            if ($request->has('bahan')) {
                $resep->bahan()->delete();
                foreach ($request->bahan as $namaBahan) {
                    Bahan::create([
                        'resep_id'   => $resep->id,
                        'nama_bahan' => $namaBahan,
                    ]);
                }
            }

            // Update langkah jika dikirim
            if ($request->has('langkah')) {
                $resep->langkah()->delete();
                foreach ($request->langkah as $index => $deskripsiLangkah) {
                    Langkah::create([
                        'resep_id'  => $resep->id,
                        'urutan'    => $index + 1,
                        'deskripsi' => $deskripsiLangkah,
                    ]);
                }
            }

            DB::commit();

            return response()->json([
                'status'  => true,
                'message' => 'Resep berhasil diperbarui',
                'data'    => new ResepResource($resep->load(['user', 'kategori', 'bahan', 'langkah']))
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
     * Admin menghapus resep
     */
    public function destroy($id)
    {
        $resep = Resep::find($id);

        if (!$resep) {
            return response()->json([
                'status' => false,
                'message' => 'Resep tidak ditemukan'
            ], 404);
        }

        try {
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
     * Setujui atau Tolak resep
     */
    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|in:approved,rejected'
        ]);

        $resep = Resep::find($id);

        if (!$resep) {
            return response()->json([
                'status' => false,
                'message' => 'Resep tidak ditemukan'
            ], 404);
        }

        $resep->update([
            'status' => $request->status
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Status resep berhasil diperbarui',
            'data' => $resep
        ]);
    }

    /**
     * Ubah section resep (populer, terbaru)
     */
    public function updateSection(Request $request, $id)
    {
        $request->validate([
            'section' => 'required|in:populer,terbaru'
        ]);

        $resep = Resep::find($id);

        if (!$resep) {
            return response()->json([
                'status' => false,
                'message' => 'Resep tidak ditemukan'
            ], 404);
        }

        $resep->update([
            'section' => $request->section
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Section resep berhasil diperbarui',
            'data' => $resep
        ]);
    }
}
