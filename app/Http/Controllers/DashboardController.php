<?php

namespace App\Http\Controllers;

use App\Models\Category;
use App\Models\Item;
use App\Models\Transaction;
use App\Models\TransactionDetail;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->role === 'admin') {
            $data = [
                'total_books' => Item::query()->count(),
                'total_categories' => Category::query()->count(),
                'pending_requests' => Transaction::query()->where('status', 'pending')->count(),
                'borrowed_books' => TransactionDetail::query()
                    ->whereHas(
                        'transaction',
                        fn (Builder $query): Builder => $query->where('status', 'borrowed'),
                    )
                    ->sum('quantity'),
                'late_transactions' => Transaction::query()->where('status', 'late')->count(),
            ];
        } else {
            $nearestDueTransaction = $user->transactions()
                ->where('status', 'borrowed')
                ->orderBy('due_date')
                ->first(['id', 'due_date']);

            $data = [
                'active_loans' => $user->transactions()->where('status', 'borrowed')->count(),
                'pending_loans' => $user->transactions()->where('status', 'pending')->count(),
                'nearest_due' => $nearestDueTransaction === null
                    ? null
                    : [
                        'transaction_id' => $nearestDueTransaction->id,
                        'due_date' => $nearestDueTransaction->due_date->toDateString(),
                    ],
                'unread_notifications' => $user->notifications()->where('is_read', false)->count(),
            ];
        }

        return response()->json([
            'message' => 'Ringkasan dashboard berhasil diambil.',
            'data' => $data,
        ]);
    }
}
