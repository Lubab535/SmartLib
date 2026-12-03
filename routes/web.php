<?php

use Illuminate\Routing\Route as RoutingRoute;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/api', function () {
    $sampleBodies = [
        'POST /api/register' => [
            'name' => 'Anggota Baru',
            'email' => 'anggota-baru@example.test',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'phone' => '081234567890',
        ],
        'POST /api/login' => [
            'email' => 'admin@libsmart.test',
            'password' => 'password',
        ],
        'POST /api/categories' => [
            'name' => 'Kategori Baru',
            'description' => 'Contoh kategori',
        ],
        'PUT /api/categories/{category}' => [
            'name' => 'Kategori Diperbarui',
            'description' => 'Deskripsi kategori',
        ],
        'PATCH /api/categories/{category}' => [
            'name' => 'Kategori Diperbarui',
            'description' => 'Deskripsi kategori',
        ],
        'POST /api/items' => [
            'category_id' => 1,
            'title' => 'Contoh Judul Buku',
            'author' => 'Nama Penulis',
            'publisher' => 'Penerbit',
            'publish_year' => 2025,
            'isbn' => '9781234567890',
            'stock' => 5,
        ],
        'PUT /api/items/{item}' => [
            'title' => 'Judul Buku Diperbarui',
            'stock' => 5,
        ],
        'PATCH /api/items/{item}' => [
            'title' => 'Judul Buku Diperbarui',
            'stock' => 5,
        ],
        'POST /api/transactions' => [
            'due_date' => '2030-01-01',
            'items' => [
                ['item_id' => 1, 'quantity' => 1],
            ],
        ],
        'PATCH /api/transactions/{transaction}/return' => [
            'items' => [
                ['item_id' => 1, 'return_condition' => 'Baik'],
            ],
        ],
    ];

    $endpoints = collect(Route::getRoutes())
        ->filter(fn (RoutingRoute $route): bool => str_starts_with($route->uri(), 'api/'))
        ->flatMap(function (RoutingRoute $route) use ($sampleBodies): array {
            $middleware = $route->gatherMiddleware();
            $access = match (true) {
                in_array('role:admin', $middleware, true) => 'Admin',
                in_array('role:user', $middleware, true) => 'Anggota',
                in_array('auth:sanctum', $middleware, true) => 'Perlu token',
                default => 'Publik',
            };

            return collect(array_values(array_diff($route->methods(), ['HEAD'])))
                ->map(function (string $method) use ($route, $access, $sampleBodies): array {
                    $uri = '/'.$route->uri();
                    $sample = $sampleBodies[$method.' '.$uri] ?? null;

                    return [
                        'method' => $method,
                        'uri' => $uri,
                        'access' => $access,
                        'sample' => $sample === null
                            ? ''
                            : json_encode($sample, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES),
                        'supports_upload' => str_contains($uri, '/items')
                            && in_array($method, ['POST', 'PUT', 'PATCH'], true),
                    ];
                })
                ->all();
        })
        ->sortBy(fn (array $endpoint): string => $endpoint['uri'].' '.$endpoint['method'])
        ->values();

    return view('api.index', compact('endpoints'));
});
