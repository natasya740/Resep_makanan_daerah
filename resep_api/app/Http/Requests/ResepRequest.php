<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class ResepRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $isStore = $this->isMethod('post');

        return [
            'kategori_id'      => ($isStore ? 'required' : 'sometimes|required') . '|exists:kategori,id',
            'nama_resep'       => ($isStore ? 'required' : 'sometimes|required') . '|string|max:255',
            'asal_daerah'      => ($isStore ? 'required' : 'sometimes|required') . '|string|max:100',
            'deskripsi'        => ($isStore ? 'required' : 'sometimes|required') . '|string',
            'waktu_memasak'    => 'nullable|string|max:100',
            'tingkat_kesulitan'=> 'nullable|string',
            'foto'             => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ];
    }

    public function messages(): array
    {
        return [
            'kategori_id.required'       => 'Kategori wajib dipilih.',
            'kategori_id.exists'         => 'Kategori tidak ditemukan.',
            'nama_resep.required'        => 'Nama resep wajib diisi.',
            'nama_resep.max'             => 'Nama resep maksimal 255 karakter.',
            'asal_daerah.required'       => 'Asal daerah wajib diisi.',
            'deskripsi.required'         => 'Deskripsi wajib diisi.',
            'waktu_memasak.required'     => 'Waktu memasak wajib diisi.',
            'tingkat_kesulitan.required' => 'Tingkat kesulitan wajib dipilih.',
            'tingkat_kesulitan.in'       => 'Tingkat kesulitan harus: mudah, sedang, atau sulit.',
            'foto.image'                 => 'Berkas harus berupa gambar.',
            'foto.mimes'                 => 'Format gambar harus jpg, jpeg, atau png.',
            'foto.max'                   => 'Ukuran gambar maksimal 2MB.',
        ];
    }
}