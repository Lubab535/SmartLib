<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthControllerTest extends TestCase
{
    use RefreshDatabase;

    public function test_registration_creates_a_user_and_returns_a_sanctum_token(): void
    {
        $response = $this->postJson('/api/register', [
            'name' => 'Anggota Baru',
            'email' => 'anggota@example.test',
            'password' => 'secure-password',
            'password_confirmation' => 'secure-password',
            'phone' => '081234567890',
            'role' => 'admin',
        ]);

        $response->assertCreated()
            ->assertJsonPath('message', 'Registrasi berhasil.')
            ->assertJsonPath('data.user.email', 'anggota@example.test')
            ->assertJsonPath('data.user.role', 'user')
            ->assertJsonMissingPath('data.user.password');

        $this->assertDatabaseHas('users', [
            'email' => 'anggota@example.test',
            'role' => 'user',
        ]);
        $this->assertTrue(Hash::check(
            'secure-password',
            User::where('email', 'anggota@example.test')->value('password'),
        ));
        $this->assertDatabaseCount('personal_access_tokens', 1);

        $this->withToken($response->json('data.token'))
            ->getJson('/api/user')
            ->assertOk()
            ->assertJsonMissingPath('password');
    }

    public function test_registration_returns_validation_errors_for_missing_fields(): void
    {
        $response = $this->postJson('/api/register');

        $response->assertUnprocessable()
            ->assertJsonStructure([
                'message',
                'errors' => ['name', 'email', 'password', 'phone'],
            ]);

        $this->assertDatabaseCount('users', 0);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_login_returns_a_token_and_safe_user_data_for_valid_credentials(): void
    {
        $user = User::factory()->create([
            'email' => 'anggota@example.test',
            'password' => 'secure-password',
        ]);

        $response = $this->postJson('/api/login', [
            'email' => 'anggota@example.test',
            'password' => 'secure-password',
        ]);

        $response->assertOk()
            ->assertJsonPath('message', 'Login berhasil.')
            ->assertJsonPath('data.user.id', $user->id)
            ->assertJsonPath('data.user.email', 'anggota@example.test')
            ->assertJsonMissingPath('data.user.password');

        $this->assertDatabaseCount('personal_access_tokens', 1);
    }

    public function test_login_rejects_invalid_credentials_without_creating_a_token(): void
    {
        User::factory()->create([
            'email' => 'anggota@example.test',
            'password' => 'secure-password',
        ]);

        $this->postJson('/api/login', [
            'email' => 'anggota@example.test',
            'password' => 'incorrect-password',
        ])
            ->assertUnauthorized()
            ->assertJsonPath('message', 'Email atau password salah.')
            ->assertJsonPath('data', null);

        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_logout_revokes_only_the_token_used_for_the_request(): void
    {
        $user = User::factory()->create();
        $currentToken = $user->createToken('current-device');
        $otherToken = $user->createToken('other-device');

        $this->withToken($currentToken->plainTextToken)
            ->postJson('/api/logout')
            ->assertOk()
            ->assertJsonPath('message', 'Logout berhasil.')
            ->assertJsonPath('data', null);

        $this->assertDatabaseCount('personal_access_tokens', 1);
        $this->assertDatabaseMissing('personal_access_tokens', [
            'id' => $currentToken->accessToken->getKey(),
        ]);

        $this->app['auth']->forgetGuards();
        $this->withToken($currentToken->plainTextToken)
            ->getJson('/api/user')
            ->assertUnauthorized();

        $this->app['auth']->forgetGuards();
        $this->withToken($otherToken->plainTextToken)
            ->getJson('/api/user')
            ->assertOk();
    }
}
