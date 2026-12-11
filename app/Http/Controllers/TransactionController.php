<?php

namespace App\Http\Controllers;

use App\Http\Requests\ListTransactionsRequest;
use App\Http\Requests\ReturnTransactionRequest;
use App\Http\Requests\StoreTransactionRequest;
use App\Http\Resources\TransactionResource;
use App\Models\Item;
use App\Models\Notification;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class TransactionController extends Controller
{
    public function store(StoreTransactionRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $transaction = DB::transaction(function () use ($request, $validated): Transaction {
            $itemIds = collect($validated['items'])
                ->pluck('item_id')
                ->map(fn (int|string $id): int => (int) $id)
                ->sort()
                ->values();
            $items = Item::query()
                ->whereIn('id', $itemIds)
                ->orderBy('id')
                ->lockForUpdate()
                ->get()
                ->keyBy('id');

            foreach ($validated['items'] as $requestedItem) {
                $item = $items->get((int) $requestedItem['item_id']);

                if (! $item || $item->stock < $requestedItem['quantity']) {
                    throw ValidationException::withMessages([
                        'items' => ['Stok buku tidak mencukupi untuk jumlah yang diminta.'],
                    ]);
                }
            }

            $transaction = Transaction::create([
                'user_id' => $request->user()->id,
                'admin_id' => null,
                'loan_date' => today()->toDateString(),
                'due_date' => $validated['due_date'],
                'return_date' => null,
                'status' => 'pending',
                'fine_amount' => 0,
            ]);

            foreach ($validated['items'] as $requestedItem) {
                $transaction->details()->create([
                    'item_id' => $requestedItem['item_id'],
                    'quantity' => $requestedItem['quantity'],
                ]);
            }

            User::query()
                ->where('role', 'admin')
                ->get()
                ->each(function (User $admin) use ($transaction): void {
                    Notification::create([
                        'user_id' => $admin->id,
                        'transaction_id' => $transaction->id,
                        'title' => 'Pengajuan peminjaman baru',
                        'message' => 'Ada pengajuan peminjaman baru yang menunggu persetujuan.',
                        'type' => 'info',
                    ]);
                });

            return $transaction->load('details.item.category');
        });

        return TransactionResource::make($transaction)
            ->additional(['message' => 'Pengajuan peminjaman berhasil dibuat.'])
            ->response()
            ->setStatusCode(201);
    }

    public function index(ListTransactionsRequest $request): AnonymousResourceCollection
    {
        $user = $request->user();
        $filters = $request->validated();
        $statusFilters = $filters['status'] ?? [];
        sort($statusFilters);
        $isActiveLoanFilter = $statusFilters === ['borrowed', 'late'];

        $transactions = Transaction::query()
            ->with('details.item.category')
            ->when(
                $user->role !== 'admin',
                fn (Builder $query): Builder => $query->where('user_id', $user->id),
            )
            ->when(
                filled($filters['status'] ?? null),
                fn (Builder $query): Builder => $query->whereIn('status', $filters['status']),
            )
            ->when(
                $isActiveLoanFilter,
                fn (Builder $query): Builder => $query
                    ->whereNull('return_date')
                    ->orderByRaw("CASE WHEN status = 'late' THEN 0 ELSE 1 END"),
            )
            ->latest('id')
            ->paginate($filters['per_page'] ?? 15)
            ->appends(collect($filters)->except(['page', 'per_page'])->all());

        return TransactionResource::collection($transactions)->additional([
            'message' => 'Daftar transaksi berhasil diambil.',
        ]);
    }

    public function show(Request $request, Transaction $transaction): JsonResponse
    {
        if (
            $request->user()->role !== 'admin'
            && $transaction->user_id !== $request->user()->id
        ) {
            return response()->json([
                'message' => 'Transaksi tidak ditemukan.',
                'data' => null,
            ], 404);
        }

        return TransactionResource::make($transaction->load('details.item.category'))
            ->additional(['message' => 'Detail transaksi berhasil diambil.'])
            ->response();
    }

    public function approve(Request $request, Transaction $transaction): JsonResponse
    {
        $result = DB::transaction(function () use ($request, $transaction): Transaction|JsonResponse {
            $transaction = Transaction::query()
                ->whereKey($transaction->getKey())
                ->lockForUpdate()
                ->firstOrFail();

            if ($transaction->status !== 'pending') {
                return $this->stateConflict('Hanya pengajuan berstatus pending yang dapat disetujui.');
            }

            $details = $transaction->details()
                ->orderBy('item_id')
                ->lockForUpdate()
                ->get();

            if ($details->isEmpty()) {
                return $this->stateConflict('Pengajuan tidak memiliki rincian buku untuk disetujui.');
            }

            $items = Item::query()
                ->whereIn('id', $details->pluck('item_id'))
                ->orderBy('id')
                ->lockForUpdate()
                ->get()
                ->keyBy('id');

            foreach ($details as $detail) {
                $item = $items->get($detail->item_id);

                if (! $item || $item->stock < $detail->quantity) {
                    return $this->stateConflict(
                        'Stok buku tidak mencukupi untuk menyetujui pengajuan ini.',
                    );
                }
            }

            foreach ($details as $detail) {
                $items->get($detail->item_id)->decrement('stock', $detail->quantity);
            }

            $transaction->update([
                'status' => 'borrowed',
                'admin_id' => $request->user()->id,
            ]);

            Notification::create([
                'user_id' => $transaction->user_id,
                'transaction_id' => $transaction->id,
                'title' => 'Peminjaman disetujui',
                'message' => 'Pengajuan peminjaman buku Anda telah disetujui.',
                'type' => 'approval',
            ]);

            return $transaction->load('details.item.category');
        });

        if ($result instanceof JsonResponse) {
            return $result;
        }

        return TransactionResource::make($result)
            ->additional(['message' => 'Peminjaman berhasil disetujui.'])
            ->response();
    }

    public function reject(Request $request, Transaction $transaction): JsonResponse
    {
        $result = DB::transaction(function () use ($request, $transaction): Transaction|JsonResponse {
            $transaction = Transaction::query()
                ->whereKey($transaction->getKey())
                ->lockForUpdate()
                ->firstOrFail();

            if ($transaction->status !== 'pending') {
                return $this->stateConflict('Hanya pengajuan berstatus pending yang dapat ditolak.');
            }

            $transaction->update([
                'status' => 'rejected',
                'admin_id' => $request->user()->id,
            ]);

            Notification::create([
                'user_id' => $transaction->user_id,
                'transaction_id' => $transaction->id,
                'title' => 'Peminjaman ditolak',
                'message' => 'Pengajuan peminjaman buku Anda ditolak.',
                'type' => 'approval',
            ]);

            return $transaction->load('details.item.category');
        });

        if ($result instanceof JsonResponse) {
            return $result;
        }

        return TransactionResource::make($result)
            ->additional(['message' => 'Pengajuan peminjaman berhasil ditolak.'])
            ->response();
    }

    public function return(ReturnTransactionRequest $request, Transaction $transaction): JsonResponse
    {
        $validatedItems = collect($request->validated('items'))->keyBy('item_id');
        $result = DB::transaction(function () use ($transaction, $validatedItems): Transaction|JsonResponse {
            $transaction = Transaction::query()
                ->whereKey($transaction->getKey())
                ->lockForUpdate()
                ->firstOrFail();

            if (
                ! in_array($transaction->status, ['borrowed', 'late'], true)
                || $transaction->return_date !== null
            ) {
                return $this->stateConflict(
                    'Hanya transaksi borrowed atau late yang belum dikembalikan yang dapat diproses.',
                );
            }

            $details = $transaction->details()
                ->orderBy('item_id')
                ->lockForUpdate()
                ->get();
            $detailItemIds = $details->pluck('item_id')->map(
                fn (int|string $id): int => (int) $id,
            )->sort()->values()->all();
            $providedItemIds = $validatedItems->keys()->map(
                fn (int|string $id): int => (int) $id,
            )->sort()->values()->all();

            if ($detailItemIds !== $providedItemIds) {
                throw ValidationException::withMessages([
                    'items' => ['Kondisi pengembalian harus diberikan untuk setiap buku dalam transaksi.'],
                ]);
            }

            $items = Item::query()
                ->whereIn('id', $detailItemIds)
                ->orderBy('id')
                ->lockForUpdate()
                ->get()
                ->keyBy('id');

            foreach ($details as $detail) {
                if (! $items->has($detail->item_id)) {
                    return $this->stateConflict(
                        'Buku dalam transaksi tidak ditemukan; stok tidak dapat dikembalikan.',
                    );
                }
            }

            foreach ($details as $detail) {
                $item = $items->get($detail->item_id);
                $item->increment('stock', $detail->quantity);
                $detail->update([
                    'return_condition' => $validatedItems->get($detail->item_id)['return_condition'] ?? null,
                ]);
            }

            $returnDate = today();
            $isLate = $returnDate->gt($transaction->due_date);
            $lateDays = $isLate
                ? (int) $transaction->due_date->diffInDays($returnDate)
                : 0;
            $fineAmount = $lateDays * (int) config('library.daily_fine', 1000);

            $transaction->update([
                'return_date' => $returnDate->toDateString(),
                'status' => $isLate ? 'late' : 'returned',
                'fine_amount' => $fineAmount,
            ]);

            Notification::create([
                'user_id' => $transaction->user_id,
                'transaction_id' => $transaction->id,
                'title' => $isLate ? 'Denda keterlambatan' : 'Pengembalian berhasil',
                'message' => $isLate
                    ? "Pengembalian terlambat {$lateDays} hari. Denda: Rp".number_format($fineAmount, 0, ',', '.').'.'
                    : 'Buku telah dikembalikan tepat waktu.',
                'type' => $isLate ? 'fine' : 'info',
            ]);

            return $transaction->load('details.item.category');
        });

        if ($result instanceof JsonResponse) {
            return $result;
        }

        return TransactionResource::make($result)
            ->additional(['message' => 'Pengembalian buku berhasil diproses.'])
            ->response();
    }

    private function stateConflict(string $message): JsonResponse
    {
        return response()->json([
            'message' => $message,
            'data' => null,
        ], 409);
    }
}
