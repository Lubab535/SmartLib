<?php

namespace App\Http\Controllers;

use App\Http\Resources\NotificationResource;
use App\Models\Notification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class NotificationController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        return NotificationResource::collection(
            $request->user()
                ->notifications()
                ->latest('id')
                ->paginate(15),
        )->additional([
            'message' => 'Daftar notifikasi berhasil diambil.',
        ]);
    }

    public function read(Request $request, Notification $notification): JsonResponse
    {
        if ($notification->user_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Notifikasi tidak ditemukan.',
                'data' => null,
            ], 404);
        }

        $notification->update(['is_read' => true]);

        return NotificationResource::make($notification)
            ->additional(['message' => 'Notifikasi ditandai telah dibaca.'])
            ->response();
    }
}
