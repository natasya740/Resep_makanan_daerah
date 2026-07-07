<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class BahanRequest extends FormRequest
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
            'nama_bahan' => 'required|string|max:255',
            'jumlah' => 'required|string|max:100',
            'satuan' => 'required|string|max:100',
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
            'nama_bahan.required' => 'Nama bahan wajib diisi.',
            'nama_bahan.max' => 'Nama bahan maksimal 255 karakter.',
            'jumlah.required' => 'Jumlah bahan wajib diisi.',
            'jumlah.max' => 'Jumlah bahan maksimal 100 karakter.',
            'satuan.required' => 'Satuan bahan wajib diisi.',
            'satuan.max' => 'Satuan bahan maksimal 100 karakter.',
        ];
    }
}
