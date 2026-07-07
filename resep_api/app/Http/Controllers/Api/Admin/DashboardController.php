<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Resep;
use App\Models\Kategori;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Carbon\Carbon;
use App\Http\Resources\ResepResource;

class DashboardController extends Controller
{
    /**
     * Menampilkan statistik admin dashboard
     */
    public function index()
    {
        $totalResep = Resep::count();
        $menungguValidasi = Resep::where('status', 'pending')->count();
        $resepDisetujui = Resep::where('status', 'approved')->count();
        $totalPengguna = User::where('role', 'user')->count();

        // Resep terbaru yang menunggu validasi (dari pengguna)
        $resepTerbaruMenunggu = ResepResource::collection(Resep::with(['user'])
            ->where('status', 'pending')
            ->latest()
            ->take(5)
            ->get());

        // Resep terbaru yang dibuat admin
        $resepTerbaruAdmin = ResepResource::collection(Resep::with(['user', 'kategori'])
            ->whereHas('user', function ($q) {
                $q->where('role', 'admin');
            })
            ->where('status', 'approved')
            ->latest()
            ->take(5)
            ->get());

        return response()->json([
            'status' => true,
            'message' => 'Data dashboard admin',
            'data' => [
                'total_resep' => $totalResep,
                'menunggu_validasi' => $menungguValidasi,
                'resep_disetujui' => $resepDisetujui,
                'total_pengguna' => $totalPengguna,
                'resep_terbaru_menunggu' => $resepTerbaruMenunggu,
                'resep_terbaru_admin' => $resepTerbaruAdmin,
            ]
        ]);
    }
}
