<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

class RoleMiddlewareTest extends TestCase
{
    use RefreshDatabase;

    public function test_role_middleware_allows_a_user_with_the_required_role(): void
    {
        Route::get('/api/admin-probe', fn () => response()->json([
            'message' => 'Akses diberikan.',
            'data' => null,
        ]))->middleware(['auth:sanctum', 'role:admin']);

        $admin = User::factory()->create(['role' => 'admin']);

        $this->actingAs($admin)
            ->getJson('/api/admin-probe')
            ->assertOk()
            ->assertJsonPath('message', 'Akses diberikan.');
    }

    public function test_role_middleware_forbids_a_user_without_the_required_role(): void
    {
        Route::get('/api/admin-probe', fn () => response()->json([
            'message' => 'Akses diberikan.',
            'data' => null,
        ]))->middleware(['auth:sanctum', 'role:admin']);

        $user = User::factory()->create(['role' => 'user']);

        $this->actingAs($user)
            ->getJson('/api/admin-probe')
            ->assertForbidden()
            ->assertJsonPath('message', 'Anda tidak memiliki akses untuk melakukan tindakan ini.')
            ->assertJsonPath('data', null);
    }
}
