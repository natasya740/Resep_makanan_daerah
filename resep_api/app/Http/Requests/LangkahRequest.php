<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class LangkahRequest extends FormRequest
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
        $isStore = $this->isMethod('post');

        return [
            'resep_id' => $isStore ? 'required|exists:resep,id' : 'nullable|exists:resep,id',
            'urutan' => 'required|integer|min:1',
            'deskripsi' => 'required|string',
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
            'urutan.required' => 'Urutan langkah wajib diisi.',
            'urutan.integer' => 'Urutan harus berupa angka.',
            'urutan.min' => 'Urutan minimal bernilai 1.',
            'deskripsi.required' => 'Deskripsi langkah wajib diisi.',
        ];
    }
}
