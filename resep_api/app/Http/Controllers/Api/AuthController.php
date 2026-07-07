<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Http\Resources\UserResource;

class AuthController extends Controller
{
    /**
     * Register Mahasiswa
     * POST /api/register
     */
    public function register(RegisterRequest $request)
    {
        try {
            $user = User::create([
                'nama'     => $request->nama,
                'email'    => $request->email,
                'password' => Hash::make($request->password),
                'role'     => 'mahasiswa',
                'status'   => 'aktif',
                'foto'     => null,
            ]);

            $token = $user->createToken('auth_token')->plainTextToken;

            return response()->json([
                'status'  => true,
                'message' => 'Register berhasil',
                'token'   => $token,
                'data'    => new UserResource($user)
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal melakukan registrasi',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Login
     * POST /api/login
     */
    public function login(LoginRequest $request)
    {
        try {
            $user = User::where('email', $request->email)->first();

            if (!$user) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Email tidak terdaftar'
                ], 401);
            }

            if (!Hash::check($request->password, $user->password)) {
                return response()->json([
                    'status'  => false,
                    'message' => 'Password salah'
                ], 401);
            }

            if ($user->status !== 'aktif') {
                return response()->json([
                    'status'  => false,
                    'message' => 'Akun Anda telah dinonaktifkan. Hubungi administrator.'
                ], 403);
            }

            // Hapus token lama agar tidak menumpuk
            $user->tokens()->delete();

            $token = $user->createToken('auth_token')->plainTextToken;

            return response()->json([
                'status'  => true,
                'message' => 'Login berhasil',
                'token'   => $token,
                'data'    => new UserResource($user)
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal melakukan login',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Logout
     * POST /api/logout
     */
    public function logout(Request $request)
    {
        try {
            $request->user()->currentAccessToken()->delete();

            return response()->json([
                'status'  => true,
                'message' => 'Logout berhasil'
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => false,
                'message' => 'Gagal melakukan logout',
                'error'   => $e->getMessage()
            ], 500);
        }
    }
}