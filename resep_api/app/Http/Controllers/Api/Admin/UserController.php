<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use App\Http\Resources\UserResource;
use Illuminate\Support\Facades\Storage;

class UserController extends Controller
{
    /**
     * Menampilkan semua user
     */
    public function index()
    {
        $users = User::where('role', 'user')->latest()->get();

        return response()->json([
            'status' => true,
            'message' => 'Daftar user berhasil diambil',
            'data' => UserResource::collection($users)
        ]);
    }

    /**
     * Mengubah status user (aktif / nonaktif)
     */
    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|in:aktif,nonaktif'
        ]);

        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'User tidak ditemukan'
            ], 404);
        }

        $user->update([
            'status' => $request->status
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Status user berhasil diperbarui',
            'data' => new UserResource($user)
        ]);
    }

    /**
     * Menghapus user
     */
    public function destroy($id)
    {
        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'User tidak ditemukan'
            ], 404);
        }

        if ($user->id === auth()->id()) {
            return response()->json([
                'status' => false,
                'message' => 'Anda tidak dapat menghapus akun Anda sendiri'
            ], 400);
        }

        // Hapus foto jika ada
        if ($user->foto && Storage::disk('public')->exists($user->foto)) {
            Storage::disk('public')->delete($user->foto);
        }

        $user->delete();

        return response()->json([
            'status' => true,
            'message' => 'User berhasil dihapus'
        ]);
    }
}
