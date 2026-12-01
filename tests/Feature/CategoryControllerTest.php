<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Item;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CategoryControllerTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_and_user_can_list_categories(): void
    {
        Category::create(['name' => 'Fiksi', 'description' => 'Cerita rekaan.']);

        foreach (['user', 'admin'] as $role) {
            $this->actingAs(User::factory()->create(['role' => $role]))
                ->getJson('/api/categories')
                ->assertOk()
                ->assertJsonPath('message', 'Daftar kategori berhasil diambil.')
                ->assertJsonPath('data.0.name', 'Fiksi');
        }
    }

    public function test_user_cannot_create_or_delete_categories(): void
    {
        $category = Category::create(['name' => 'Fiksi']);
        $user = User::factory()->create(['role' => 'user']);

        $this->actingAs($user)
            ->postJson('/api/categories', ['name' => 'Sejarah'])
            ->assertForbidden();

        $this->deleteJson("/api/categories/{$category->id}")
            ->assertForbidden();

        $this->assertDatabaseCount('categories', 1);
    }

    public function test_admin_can_create_update_and_delete_a_category(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);

        $createResponse = $this->actingAs($admin)
            ->postJson('/api/categories', [
                'name' => 'Teknologi',
                'description' => 'Buku teknologi.',
            ]);

        $createResponse->assertCreated()
            ->assertJsonPath('message', 'Kategori berhasil dibuat.')
            ->assertJsonPath('data.name', 'Teknologi');

        $categoryId = $createResponse->json('data.id');

        $this->putJson("/api/categories/{$categoryId}", [
            'name' => 'Teknologi Informasi',
        ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Teknologi Informasi');

        $this->deleteJson("/api/categories/{$categoryId}")
            ->assertOk()
            ->assertJsonPath('message', 'Kategori berhasil dihapus.')
            ->assertJsonPath('data', null);

        $this->assertDatabaseMissing('categories', ['id' => $categoryId]);
    }

    public function test_category_delete_returns_conflict_when_books_reference_it(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $category = Category::create(['name' => 'Fiksi']);
        Item::create([
            'category_id' => $category->id,
            'title' => 'Buku Contoh',
            'author' => 'Penulis',
            'publisher' => 'Penerbit',
            'publish_year' => 2020,
            'isbn' => 'ISBN-CONFLICT-1',
            'stock' => 2,
        ]);

        $this->actingAs($admin)
            ->deleteJson("/api/categories/{$category->id}")
            ->assertConflict()
            ->assertJsonPath(
                'message',
                'Kategori tidak dapat dihapus karena masih digunakan oleh buku.',
            );

        $this->assertModelExists($category);
    }

    public function test_category_validation_returns_errors_for_duplicate_names(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        Category::create(['name' => 'Fiksi']);

        $this->actingAs($admin)
            ->postJson('/api/categories', ['name' => 'Fiksi'])
            ->assertUnprocessable()
            ->assertInvalid(['name']);

        $this->assertDatabaseCount('categories', 1);
    }
}
