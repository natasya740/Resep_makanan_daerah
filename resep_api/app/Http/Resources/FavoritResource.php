<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class FavoritResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'resep_id' => $this->resep_id,
            'resep' => new ResepResource($this->whenLoaded('resep')),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
