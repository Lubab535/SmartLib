<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Item;
use App\Models\Notification;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TransactionWorkflowTest extends TestCase
{
    use RefreshDatabase;

    public function test_member_request_is_approved_and_returned_late_with_a_fine(): void
    {
        $this->travelTo('2026-12-01 08:00:00');
        $member = User::factory()->create(['role' => 'user']);
        $admin = User::factory()->create(['role' => 'admin']);
        $category = Category::create(['name' => 'Teknologi']);
        $item = $this->createItem($category);

        $requestResponse = $this->actingAs($member)
            ->postJson('/api/transactions', [
                'due_date' => '2026-12-02',
                'items' => [
                    ['item_id' => $item->id, 'quantity' => 1],
                ],
            ]);

        $requestResponse->assertCreated()
            ->assertJsonPath('message', 'Pengajuan peminjaman berhasil dibuat.')
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.details.0.item.title', 'Buku Pengujian');

        $transactionId = $requestResponse->json('data.id');
        $this->assertDatabaseHas('notifications', [
            'user_id' => $admin->id,
            'transaction_id' => $transactionId,
            'type' => 'info',
        ]);
        $this->assertSame(3, $item->refresh()->stock);

        $this->actingAs($admin)
            ->patchJson("/api/transactions/{$transactionId}/approve")
            ->assertOk()
            ->assertJsonPath('data.status', 'borrowed')
            ->assertJsonPath('data.admin_id', $admin->id);

        $this->assertSame(2, $item->refresh()->stock);
        $this->assertDatabaseHas('notifications', [
            'user_id' => $member->id,
            'transaction_id' => $transactionId,
            'type' => 'approval',
        ]);

        $this->travelTo('2026-12-04 08:00:00');
        $this->artisan('loans:send-reminders')->assertSuccessful();

        $this->actingAs($member)
            ->getJson("/api/transactions/{$transactionId}")
            ->assertOk()
            ->assertJsonPath('data.status', 'late')
            ->assertJsonPath('data.is_overdue', true)
            ->assertJsonPath('data.late_days', 2)
            ->assertJsonPath('data.estimated_fine', 2000);

        $this->actingAs($admin)
            ->patchJson("/api/transactions/{$transactionId}/return", [
                'items' => [
                    ['item_id' => $item->id, 'return_condition' => 'baik'],
                ],
            ])
            ->assertOk()
            ->assertJsonPath('data.status', 'late')
            ->assertJsonPath('data.return_date', '2026-12-04')
            ->assertJsonPath('data.fine_amount', '2000.00')
            ->assertJsonPath('data.is_overdue', false)
            ->assertJsonPath('data.late_days', 2)
            ->assertJsonPath('data.estimated_fine', '2000.00')
            ->assertJsonPath('data.details.0.return_condition', 'baik');

        $this->assertSame(3, $item->refresh()->stock);
        $this->assertDatabaseHas('transactions', [
            'id' => $transactionId,
            'status' => 'late',
            'fine_amount' => 2000,
        ]);
        $this->assertDatabaseHas('notifications', [
            'user_id' => $member->id,
            'transaction_id' => $transactionId,
            'type' => 'fine',
        ]);

        $this->actingAs($admin)
            ->patchJson("/api/transactions/{$transactionId}/approve")
            ->assertConflict();
        $this->assertSame(3, $item->refresh()->stock);

        $this->actingAs($member)
            ->getJson('/api/transactions?status=late')
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.id', $transactionId);

        $this->actingAs($member)
            ->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.active_loans', 0)
            ->assertJsonPath('data.pending_loans', 0)
            ->assertJsonPath('data.nearest_due', null)
            ->assertJsonPath('data.unread_notifications', 3);

        $this->actingAs($admin)
            ->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.total_books', 1)
            ->assertJsonPath('data.total_categories', 1)
            ->assertJsonPath('data.pending_requests', 0)
            ->assertJsonPath('data.borrowed_books', 0)
            ->assertJsonPath('data.late_transactions', 0);
    }

    public function test_request_rejects_insufficient_stock_without_creating_a_loan(): void
    {
        $this->travelTo('2026-12-01 08:00:00');
        $member = User::factory()->create(['role' => 'user']);
        $category = Category::create(['name' => 'Fiksi']);
        $item = $this->createItem($category, stock: 1);

        $this->actingAs($member)
            ->postJson('/api/transactions', [
                'due_date' => '2026-12-02',
                'items' => [
                    ['item_id' => $item->id, 'quantity' => 2],
                ],
            ])
            ->assertUnprocessable()
            ->assertInvalid(['items']);

        $this->assertDatabaseCount('transactions', 0);
        $this->assertDatabaseCount('transaction_details', 0);
        $this->assertSame(1, $item->refresh()->stock);
    }

    public function test_approval_rechecks_stock_and_keeps_the_request_pending_when_stock_is_short(): void
    {
        $this->travelTo('2026-12-01 08:00:00');
        $member = User::factory()->create(['role' => 'user']);
        $admin = User::factory()->create(['role' => 'admin']);
        $category = Category::create(['name' => 'Pendidikan']);
        $item = $this->createItem($category);

        $transaction = $this->actingAs($member)
            ->postJson('/api/transactions', [
                'due_date' => '2026-12-02',
                'items' => [
                    ['item_id' => $item->id, 'quantity' => 2],
                ],
            ])
            ->assertCreated()
            ->json('data.id');

        $item->update(['stock' => 1]);

        $this->actingAs($admin)
            ->patchJson("/api/transactions/{$transaction}/approve")
            ->assertConflict()
            ->assertJsonPath('data', null);

        $this->assertDatabaseHas('transactions', [
            'id' => $transaction,
            'status' => 'pending',
        ]);
        $this->assertSame(1, $item->refresh()->stock);
        $this->assertDatabaseCount('notifications', 1);
    }

    public function test_admin_can_reject_a_pending_request_without_changing_stock(): void
    {
        $this->travelTo('2026-12-01 08:00:00');
        $member = User::factory()->create(['role' => 'user']);
        $admin = User::factory()->create(['role' => 'admin']);
        $category = Category::create(['name' => 'Sejarah']);
        $item = $this->createItem($category);

        $transactionId = $this->actingAs($member)
            ->postJson('/api/transactions', [
                'due_date' => '2026-12-02',
                'items' => [
                    ['item_id' => $item->id, 'quantity' => 1],
                ],
            ])
            ->assertCreated()
            ->json('data.id');

        $this->actingAs($admin)
            ->patchJson("/api/transactions/{$transactionId}/reject")
            ->assertOk()
            ->assertJsonPath('data.status', 'rejected')
            ->assertJsonPath('data.admin_id', $admin->id);

        $this->assertSame(3, $item->refresh()->stock);
        $this->assertDatabaseHas('notifications', [
            'user_id' => $member->id,
            'transaction_id' => $transactionId,
            'type' => 'approval',
            'title' => 'Peminjaman ditolak',
        ]);
    }

    public function test_on_time_return_sets_zero_fine_and_restores_stock(): void
    {
        $this->travelTo('2026-12-01 08:00:00');
        $member = User::factory()->create(['role' => 'user']);
        $admin = User::factory()->create(['role' => 'admin']);
        $category = Category::create(['name' => 'Ilmu Pengetahuan']);
        $item = $this->createItem($category);

        $transactionId = $this->actingAs($member)
            ->postJson('/api/transactions', [
                'due_date' => '2026-12-02',
                'items' => [
                    ['item_id' => $item->id, 'quantity' => 1],
                ],
            ])
            ->assertCreated()
            ->json('data.id');

        $this->actingAs($admin)
            ->patchJson("/api/transactions/{$transactionId}/approve")
            ->assertOk();

        $this->travelTo('2026-12-02 08:00:00');
        $this->actingAs($admin)
            ->patchJson("/api/transactions/{$transactionId}/return", [
                'items' => [
                    ['item_id' => $item->id, 'return_condition' => 'baik'],
                ],
            ])
            ->assertOk()
            ->assertJsonPath('data.status', 'returned')
            ->assertJsonPath('data.fine_amount', '0.00');

        $this->assertSame(3, $item->refresh()->stock);
        $this->assertDatabaseHas('transactions', [
            'id' => $transactionId,
            'status' => 'returned',
            'fine_amount' => 0,
        ]);
    }

    public function test_member_can_only_read_and_mark_their_own_notifications(): void
    {
        $member = User::factory()->create(['role' => 'user']);
        $otherMember = User::factory()->create(['role' => 'user']);
        $notification = Notification::create([
            'user_id' => $member->id,
            'title' => 'Info',
            'message' => 'Pesan untuk anggota.',
            'type' => 'info',
        ]);
        $otherNotification = Notification::create([
            'user_id' => $otherMember->id,
            'title' => 'Info lain',
            'message' => 'Pesan untuk anggota lain.',
            'type' => 'info',
        ]);

        $this->actingAs($member)
            ->getJson('/api/notifications')
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.id', $notification->id);

        $this->patchJson("/api/notifications/{$notification->id}/read")
            ->assertOk()
            ->assertJsonPath('data.is_read', true);

        $this->patchJson("/api/notifications/{$otherNotification->id}/read")
            ->assertNotFound();

        $this->assertDatabaseHas('notifications', [
            'id' => $notification->id,
            'is_read' => true,
        ]);
        $this->assertDatabaseHas('notifications', [
            'id' => $otherNotification->id,
            'is_read' => false,
        ]);
    }

    public function test_member_cannot_view_another_members_transaction(): void
    {
        $member = User::factory()->create(['role' => 'user']);
        $otherMember = User::factory()->create(['role' => 'user']);
        $transaction = Transaction::create([
            'user_id' => $otherMember->id,
            'loan_date' => '2026-12-01',
            'due_date' => '2026-12-02',
            'status' => 'pending',
            'fine_amount' => 0,
        ]);

        $this->actingAs($member)
            ->getJson("/api/transactions/{$transaction->id}")
            ->assertNotFound()
            ->assertJsonPath('data', null);
    }

    public function test_transaction_index_scopes_members_and_applies_status_filter(): void
    {
        $this->travelTo('2026-12-01 08:00:00');
        $member = User::factory()->create(['role' => 'user']);
        $otherMember = User::factory()->create(['role' => 'user']);
        $admin = User::factory()->create(['role' => 'admin']);
        $membersPendingLoan = $this->createTransaction($member, 'pending');
        $this->createTransaction($member, 'borrowed');
        $membersLateLoan = $this->createTransaction($member, 'late');
        $this->createTransaction($member, 'late', returnDate: '2026-12-01');
        $this->createTransaction($otherMember, 'pending');

        $this->actingAs($member)
            ->getJson('/api/transactions?status=pending')
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.id', $membersPendingLoan->id);

        $this->actingAs($admin)
            ->getJson('/api/transactions')
            ->assertOk()
            ->assertJsonPath('meta.total', 5);

        $this->getJson('/api/transactions?status=borrowed')
            ->assertOk()
            ->assertJsonPath('meta.total', 1);

        $this->getJson('/api/transactions?status=borrowed,late')
            ->assertOk()
            ->assertJsonPath('meta.total', 2)
            ->assertJsonPath('data.0.id', $membersLateLoan->id);

        $this->getJson('/api/transactions?status=borrowed,unknown')
            ->assertUnprocessable()
            ->assertInvalid(['status.1']);
    }

    private function createItem(Category $category, int $stock = 3): Item
    {
        return Item::create([
            'category_id' => $category->id,
            'title' => 'Buku Pengujian',
            'author' => 'Penulis',
            'publisher' => 'Penerbit',
            'publish_year' => 2024,
            'isbn' => 'ISBN-WORKFLOW-1',
            'stock' => $stock,
        ]);
    }

    private function createTransaction(
        User $member,
        string $status,
        ?string $returnDate = null,
    ): Transaction {
        return Transaction::create([
            'user_id' => $member->id,
            'loan_date' => today()->toDateString(),
            'due_date' => today()->addDay()->toDateString(),
            'return_date' => $returnDate,
            'status' => $status,
            'fine_amount' => 0,
        ]);
    }
}
