<?php

namespace App\Http\Controllers;

use App\Http\Requests\ListItemsRequest;
use App\Http\Requests\StoreItemRequest;
use App\Http\Requests\UpdateItemRequest;
use App\Http\Resources\ItemResource;
use App\Models\Item;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

class ItemController extends Controller
{
    public function index(ListItemsRequest $request): AnonymousResourceCollection
    {
        $filters = $request->validated();
        $items = Item::query()
            ->with('category')
            ->when(
                filled($filters['search'] ?? null),
                function (Builder $query) use ($filters): void {
                    $search = $filters['search'];

                    $query->where(function (Builder $query) use ($search): void {
                        $query->where('title', 'like', "%{$search}%")
                            ->orWhere('author', 'like', "%{$search}%");
                    });
                },
            )
            ->when(
                isset($filters['category_id']),
                fn (Builder $query): Builder => $query->where('category_id', $filters['category_id']),
            )
            ->when(
                filled($filters['author'] ?? null),
                fn (Builder $query): Builder => $query->where(
                    'author',
                    'like',
                    '%'.$filters['author'].'%',
                ),
            )
            ->orderBy('title')
            ->paginate($filters['per_page'] ?? 15)
            ->appends(collect($filters)->except(['page', 'per_page'])->all());

        return ItemResource::collection($items)->additional([
            'message' => 'Daftar buku berhasil diambil.',
        ]);
    }

    public function store(StoreItemRequest $request): JsonResponse
    {
        $attributes = $request->validated();
        $cover = $attributes['cover'] ?? null;
        unset($attributes['cover']);

        if ($cover instanceof UploadedFile) {
            $attributes['cover_url'] = $this->storeCover($cover);
        }

        $item = Item::create($attributes)->load('category');

        return ItemResource::make($item)
            ->additional(['message' => 'Buku berhasil dibuat.'])
            ->response()
            ->setStatusCode(201);
    }

    public function show(Item $item): JsonResponse
    {
        return ItemResource::make($item->load('category'))
            ->additional(['message' => 'Detail buku berhasil diambil.'])
            ->response();
    }

    public function update(UpdateItemRequest $request, Item $item): JsonResponse
    {
        $attributes = $request->validated();
        $cover = $attributes['cover'] ?? null;
        unset($attributes['cover']);

        if ($cover instanceof UploadedFile) {
            $attributes['cover_url'] = $this->storeCover($cover);
        }

        $item->update($attributes);

        return ItemResource::make($item->load('category'))
            ->additional(['message' => 'Buku berhasil diperbarui.'])
            ->response();
    }

    public function destroy(Item $item): JsonResponse
    {
        if ($item->transactionDetails()->exists()) {
            return $this->itemInUseResponse();
        }

        try {
            $item->delete();
        } catch (QueryException $exception) {
            if ($item->transactionDetails()->exists()) {
                return $this->itemInUseResponse();
            }

            throw $exception;
        }

        return response()->json([
            'message' => 'Buku berhasil dihapus.',
            'data' => null,
        ]);
    }

    private function storeCover(UploadedFile $cover): string
    {
        $path = $cover->storePublicly('books', 'public');

        if (! is_string($path)) {
            throw new RuntimeException('Sampul buku gagal disimpan ke storage public.');
        }

        return Storage::disk('public')->url($path);
    }

    private function itemInUseResponse(): JsonResponse
    {
        return response()->json([
            'message' => 'Buku tidak dapat dihapus karena sudah tercatat dalam transaksi.',
            'data' => null,
        ], 409);
    }
}
