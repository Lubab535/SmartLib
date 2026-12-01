<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreCategoryRequest;
use App\Http\Requests\UpdateCategoryRequest;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class CategoryController extends Controller
{
    public function index(): AnonymousResourceCollection
    {
        return CategoryResource::collection(
            Category::query()->orderBy('name')->get(),
        )->additional([
            'message' => 'Daftar kategori berhasil diambil.',
        ]);
    }

    public function store(StoreCategoryRequest $request): JsonResponse
    {
        $category = Category::create($request->validated());

        return CategoryResource::make($category)
            ->additional(['message' => 'Kategori berhasil dibuat.'])
            ->response()
            ->setStatusCode(201);
    }

    public function update(UpdateCategoryRequest $request, Category $category): JsonResponse
    {
        $category->update($request->validated());

        return CategoryResource::make($category)
            ->additional(['message' => 'Kategori berhasil diperbarui.'])
            ->response();
    }

    public function destroy(Category $category): JsonResponse
    {
        if ($category->items()->exists()) {
            return $this->categoryInUseResponse();
        }

        try {
            $category->delete();
        } catch (QueryException $exception) {
            if ($category->items()->exists()) {
                return $this->categoryInUseResponse();
            }

            throw $exception;
        }

        return response()->json([
            'message' => 'Kategori berhasil dihapus.',
            'data' => null,
        ]);
    }

    private function categoryInUseResponse(): JsonResponse
    {
        return response()->json([
            'message' => 'Kategori tidak dapat dihapus karena masih digunakan oleh buku.',
            'data' => null,
        ], 409);
    }
}
