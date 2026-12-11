<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TransactionResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $isActive = $this->return_date === null
            && in_array($this->status, ['borrowed', 'late'], true);
        $effectiveDate = $this->return_date ?? today();
        $lateDays = $this->due_date !== null && $this->due_date->lt($effectiveDate)
            ? (int) $this->due_date->diffInDays($effectiveDate)
            : 0;
        $isOverdue = $isActive && $lateDays > 0;

        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'admin_id' => $this->admin_id,
            'loan_date' => $this->loan_date?->toDateString(),
            'due_date' => $this->due_date?->toDateString(),
            'return_date' => $this->return_date?->toDateString(),
            'status' => $this->status,
            'fine_amount' => $this->fine_amount,
            'is_overdue' => $isOverdue,
            'late_days' => $lateDays,
            'estimated_fine' => $this->return_date !== null
                ? $this->fine_amount
                : $lateDays * (int) config('library.daily_fine', 1000),
            'details' => TransactionDetailResource::collection($this->whenLoaded('details')),
        ];
    }
}
