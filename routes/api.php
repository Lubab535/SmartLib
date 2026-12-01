<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\ItemController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\TransactionController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register'])
    ->middleware('throttle:10,1');
Route::post('/login', [AuthController::class, 'login'])
    ->middleware('throttle:5,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/dashboard', DashboardController::class);

    Route::apiResource('categories', CategoryController::class)
        ->only(['index']);
    Route::apiResource('items', ItemController::class)
        ->only(['index', 'show']);

    Route::get('/transactions', [TransactionController::class, 'index']);
    Route::get('/transactions/{transaction}', [TransactionController::class, 'show']);
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::patch('/notifications/{notification}/read', [NotificationController::class, 'read']);

    Route::post('/transactions', [TransactionController::class, 'store'])
        ->middleware('role:user');

    Route::middleware('role:admin')->group(function () {
        Route::apiResource('categories', CategoryController::class)
            ->only(['store', 'update', 'destroy']);
        Route::apiResource('items', ItemController::class)
            ->only(['store', 'update', 'destroy']);
        Route::patch('/transactions/{transaction}/approve', [TransactionController::class, 'approve']);
        Route::patch('/transactions/{transaction}/reject', [TransactionController::class, 'reject']);
        Route::patch('/transactions/{transaction}/return', [TransactionController::class, 'return']);
    });

    Route::get('/user', function (Request $request) {
        return $request->user();
    });
});
