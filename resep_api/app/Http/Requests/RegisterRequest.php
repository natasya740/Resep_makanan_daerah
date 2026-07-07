<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    /**
     * Menentukan apakah request diizinkan.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Aturan validasi.
     */
    public function rules(): array
    {
        return [

            'nama' => 'required|string|max:100',

            'email' => 'required|email|unique:users,email',

            'password' => 'required|string|min:8|confirmed',

        ];
    }

    /**
     * Pesan error.
     */
    public function messages(): array
    {
        return [

            'nama.required' => 'Nama wajib diisi.',

            'nama.max' => 'Nama maksimal 100 karakter.',

            'email.required' => 'Email wajib diisi.',

            'email.email' => 'Format email tidak valid.',

            'email.unique' => 'Email sudah digunakan.',

            'password.required' => 'Password wajib diisi.',

            'password.min' => 'Password minimal 8 karakter.',

            'password.confirmed' => 'Konfirmasi password tidak sama.'

        ];
    }
}