<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class LoginRequest extends FormRequest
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

            'email' => 'required|email',

            'password' => 'required|string',

        ];
    }

    /**
     * Pesan error validasi.
     */
    public function messages(): array
    {
        return [

            'email.required' => 'Email wajib diisi.',

            'email.email' => 'Format email tidak valid.',

            'password.required' => 'Password wajib diisi.',

        ];
    }
}