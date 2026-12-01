<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Item;
use App\Models\Transaction;
use App\Models\TransactionDetail;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class ItemControllerTest extends TestCase
{
    use RefreshDatabase;

    public function test_item_list_filters_by_search_category_and_author_and_paginates(): void
    {
        $category = Category::create(['name' => 'Teknologi']);
        $otherCategory = Category::create(['name' => 'Fiksi']);
        $laravelBook = $this->createItem($category, 'Laravel Guide', 'Nadia Putri');
        $phpBook = $this->createItem($category, 'PHP Basics', 'Raka Wijaya');
        $this->createItem($otherCategory, 'Garden Book', 'Nadia Putri');
        $this->createItem($otherCategory, 'Other Title', 'Other Author');

        $user = User::factory()->create(['role' => 'user']);

        $this->actingAs($user)
            ->getJson('/api/items?search=Nadia&category_id='.$category->id.'&author=Putri')
            ->assertOk()
            ->assertJsonPath('message', 'Daftar buku berhasil diambil.')
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $laravelBook->id)
            ->assertJsonPath('data.0.category.id', $category->id);

        $this->getJson('/api/items?category_id='.$category->id.'&per_page=1&page=2')
            ->assertOk()
            ->assertJsonPath('meta.current_page', 2)
            ->assertJsonPath('meta.total', 2)
            ->assertJsonPath('data.0.id', $phpBook->id);
    }

    public function test_item_detail_is_available_to_an_authenticated_member(): void
    {
        $category = Category::create(['name' => 'Pendidikan']);
        $item = $this->createItem($category, 'Belajar Laravel', 'Dewi Anggraini');

        $this->actingAs(User::factory()->create(['role' => 'user']))
            ->getJson("/api/items/{$item->id}")
            ->assertOk()
            ->assertJsonPath('message', 'Detail buku berhasil diambil.')
            ->assertJsonPath('data.title', 'Belajar Laravel')
            ->assertJsonPath('data.category.name', 'Pendidikan');
    }

    public function test_admin_can_create_and_update_an_item_with_a_public_cover(): void
    {
        Storage::fake('public');
        $admin = User::factory()->create(['role' => 'admin']);
        $category = Category::create(['name' => 'Teknologi']);

        $createResponse = $this->actingAs($admin)
            ->post('/api/items', [
                'category_id' => $category->id,
                'title' => 'Dasar API',
                'author' => 'Penulis',
                'publisher' => 'Penerbit',
                'publish_year' => 2024,
                'isbn' => 'ISBN-COVER-1',
                'stock' => 5,
                'cover' => UploadedFile::fake()->image('cover.jpg'),
            ], ['Accept' => 'application/json']);

        $createResponse->assertCreated()
            ->assertJsonPath('message', 'Buku berhasil dibuat.')
            ->assertJsonPath('data.title', 'Dasar API');

        $storedCover = collect(Storage::disk('public')->files('books'))->first();
        $this->assertNotNull($storedCover);
        Storage::disk('public')->assertExists($storedCover);
        $this->assertSame(
            Storage::disk('public')->url($storedCover),
            $createResponse->json('data.cover_url'),
        );

        $itemId = $createResponse->json('data.id');
        $updateResponse = $this->post("/api/items/{$itemId}", [
            '_method' => 'PUT',
            'title' => 'Dasar API Modern',
            'cover' => UploadedFile::fake()->image('cover-baru.jpg'),
        ], ['Accept' => 'application/json']);

        $updateResponse->assertOk()
            ->assertJsonPath('message', 'Buku berhasil diperbarui.')
            ->assertJsonPath('data.title', 'Dasar API Modern');

        $updatedCoverUrl = $updateResponse->json('data.cover_url');
        $this->assertNotSame($createResponse->json('data.cover_url'), $updatedCoverUrl);
        Storage::disk('public')->assertExists(
            'books/'.basename((string) parse_url($updatedCoverUrl, PHP_URL_PATH)),
        );

        $this->assertDatabaseHas('items', [
            'id' => $itemId,
            'title' => 'Dasar API Modern',
        ]);
    }

    public function test_member_cannot_create_or_update_an_item(): void
    {
        $category = Category::create(['name' => 'Fiksi']);
        $item = $this->createItem($category, 'Buku Anggota', 'Penulis');

        $this->actingAs(User::factory()->create(['role' => 'user']))
            ->postJson('/api/items', [])
            ->assertForbidden();

        $this->putJson("/api/items/{$item->id}", ['title' => 'Diubah'])
            ->assertForbidden();

        $this->assertDatabaseHas('items', [
            'id' => $item->id,
            'title' => 'Buku Anggota',
        ]);
    }

    public function test_item_delete_returns_conflict_when_transactions_reference_it(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        $member = User::factory()->create(['role' => 'user']);
        $category = Category::create(['name' => 'Sejarah']);
        $item = $this->createItem($category, 'Sejarah Kota', 'Penulis');
        $transaction = Transaction::create([
            'user_id' => $member->id,
            'loan_date' => '2026-12-01',
            'due_date' => '2026-12-15',
            'status' => 'borrowed',
            'fine_amount' => 0,
        ]);
        TransactionDetail::create([
            'transaction_id' => $transaction->id,
            'item_id' => $item->id,
            'quantity' => 1,
        ]);

        $this->actingAs($admin)
            ->deleteJson("/api/items/{$item->id}")
            ->assertConflict()
            ->assertJsonPath(
                'message',
                'Buku tidak dapat dihapus karena sudah tercatat dalam transaksi.',
            );

        $this->assertModelExists($item);
    }

    public function test_item_filter_validation_rejects_an_invalid_page_size(): void
    {
        $this->actingAs(User::factory()->create(['role' => 'user']))
            ->getJson('/api/items?per_page=500')
            ->assertUnprocessable()
            ->assertInvalid(['per_page']);
    }

    private function createItem(Category $category, string $title, string $author): Item
    {
        return Item::create([
            'category_id' => $category->id,
            'title' => $title,
            'author' => $author,
            'publisher' => 'Penerbit',
            'publish_year' => 2022,
            'isbn' => 'ISBN-'.str_replace(' ', '-', $title),
            'stock' => 3,
        ]);
    }
}
