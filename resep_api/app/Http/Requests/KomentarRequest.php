<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class KomentarRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     */
    public function rules(): array
    {
        return [
            'resep_id' => 'required|exists:resep,id',
            'komentar' => 'nullable|string',
            'rating' => 'nullable|integer|min:1|max:5',
        ];
    }

    /**
     * Get error messages.
     */
    public function messages(): array
    {
        return [
            'resep_id.required' => 'ID Resep wajib diisi.',
            'resep_id.exists' => 'Resep tidak ditemukan.',
            'rating.integer' => 'Rating harus berupa angka.',
            'rating.min' => 'Rating minimal 1.',
            'rating.max' => 'Rating maksimal 5.',
        ];
    }
}
