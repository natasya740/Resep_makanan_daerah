<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class ResepResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'kategori_id' => $this->kategori_id,
            'nama_resep' => $this->nama_resep,
            'asal_daerah' => $this->asal_daerah,
            'deskripsi' => $this->deskripsi,
            'foto' => $this->foto,
            'foto_url' => $this->foto ? url('/api/file/' . $this->foto) . '?v=' . ($this->updated_at ? $this->updated_at->timestamp : time()) : null,
            'waktu_memasak' => $this->waktu_memasak,
            'tingkat_kesulitan' => $this->tingkat_kesulitan,
            'jenis_masakan' => $this->jenis_masakan,
            'porsi' => $this->porsi,
            'section' => $this->section ?? 'biasa',
            'status' => $this->status ?? 'pending',
            'pembuat' => $this->whenLoaded('user', function () {
                return $this->user->nama ?? $this->user->name ?? 'Unknown';
            }),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
            
            // Nested relations
            'user' => new UserResource($this->whenLoaded('user')),
            'kategori' => new KategoriResource($this->whenLoaded('kategori')),
            'bahan' => BahanResource::collection($this->whenLoaded('bahan')),
            'langkah' => LangkahResource::collection($this->whenLoaded('langkah')),
            'komentar' => KomentarResource::collection($this->whenLoaded('komentar')),
            
            // Aggregated fields
            'favorit_count' => (int) $this->favorit()->count(),
            'rating_rata_rata' => (float) round((float) $this->komentar()->avg('rating'), 1),
        ];
    }
}
