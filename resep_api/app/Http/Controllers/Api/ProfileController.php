<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\ProfileRequest;
use App\Http\Resources\UserResource;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;

class ProfileController extends Controller
{
    /**
     * Melihat profil user yang sedang login
     */
    public function show()
    {
        try {
            return response()->json([
                'status'  => true,
                'message' => 'Profil pengguna berhasil diambil',
                'data'    => new UserResource(auth()->user())
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengambil profil',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Mengubah profil user (nama dan email)
     * PUT /api/profile
     */
    public function update(ProfileRequest $request)
    {
        try {
            /** @var \App\Models\User $user */
            $user = auth()->user();

            $data = $request->only([
                'nama', 'email', 'phone', 'gender', 'birth_date', 'address', 'city', 'province'
            ]);

            if ($request->hasFile('foto')) {
                // Hapus foto lama jika ada
                if ($user->foto && Storage::disk('public')->exists($user->foto)) {
                    Storage::disk('public')->delete($user->foto);
                }
                $data['foto'] = $request->file('foto')->store('profile', 'public');
            }

            $user->update($data);

            return response()->json([
                'status'  => true,
                'message' => 'Profil berhasil diperbarui',
                'data'    => new UserResource($user->fresh())
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal memperbarui profil',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Upload foto profil
     * POST /api/profile/upload-photo (alias: POST /api/profile/foto)
     */
    public function updateFoto(Request $request)
    {
        try {
            $request->validate([
                'foto' => 'required|image|mimes:jpeg,png,jpg|max:2048'
            ], [
                'foto.required' => 'Foto profil wajib diunggah.',
                'foto.image'    => 'Berkas harus berupa gambar.',
                'foto.mimes'    => 'Format gambar harus jpeg, png, atau jpg.',
                'foto.max'      => 'Ukuran gambar maksimal 2MB.',
            ]);

            /** @var \App\Models\User $user */
            $user = auth()->user();

            if ($request->hasFile('foto')) {
                // Hapus foto lama jika ada
                if ($user->foto && Storage::disk('public')->exists($user->foto)) {
                    Storage::disk('public')->delete($user->foto);
                }

                $fotoPath = $request->file('foto')->store('profile', 'public');

                $user->update(['foto' => $fotoPath]);
            }

            return response()->json([
                'status'  => true,
                'message' => 'Foto profil berhasil diperbarui',
                'data'    => new UserResource($user->fresh())
            ]);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Validasi gagal',
                'errors'  => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengunggah foto profil',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Ganti password
     * PUT /api/profile/password (existing)
     * PUT /api/profile/change-password (alias baru)
     */
    public function updatePassword(Request $request)
    {
        try {
            $request->validate([
                'old_password' => 'required|string',
                'new_password' => 'required|string|min:8|confirmed',
            ], [
                'old_password.required'    => 'Password lama wajib diisi.',
                'new_password.required'    => 'Password baru wajib diisi.',
                'new_password.min'         => 'Password baru minimal 8 karakter.',
                'new_password.confirmed'   => 'Konfirmasi password baru tidak sesuai.',
            ]);

            /** @var \App\Models\User $user */
            $user = auth()->user();

            if (!Hash::check($request->old_password, $user->password)) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Password lama tidak sesuai'
                ], 422);
            }

            $user->update([
                'password' => Hash::make($request->new_password)
            ]);

            return response()->json([
                'status'  => true,
                'message' => 'Password berhasil diubah'
            ]);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Validasi gagal',
                'errors'  => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal mengubah password',
                'error'   => $e->getMessage()
            ], 500);
        }
    }
}
