<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Item;
use App\Models\Notification;
use App\Models\Transaction;
use App\Models\TransactionDetail;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DashboardControllerTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_and_admin_dashboards_return_role_specific_counts(): void
    {
        $this->travelTo('2026-12-01 08:00:00');
        $member = User::factory()->create(['role' => 'user']);
        $admin = User::factory()->create(['role' => 'admin']);
        $category = Category::create(['name' => 'Pendidikan']);
        $firstItem = $this->createItem($category, 'Buku Satu', 'ISBN-DASH-1');
        $secondItem = $this->createItem($category, 'Buku Dua', 'ISBN-DASH-2');

        $nearestLoan = $this->createTransaction($member, 'borrowed', '2026-12-02');
        $laterLoan = $this->createTransaction($member, 'borrowed', '2026-12-05');
        $this->createTransaction($member, 'pending', '2026-12-10');
        $overdueLoan = $this->createTransaction($member, 'late', '2026-11-30');
        $returnedLateLoan = $this->createTransaction(
            $member,
            'late',
            '2026-11-28',
            '2026-11-30',
        );

        TransactionDetail::create([
            'transaction_id' => $nearestLoan->id,
            'item_id' => $firstItem->id,
            'quantity' => 2,
        ]);
        TransactionDetail::create([
            'transaction_id' => $laterLoan->id,
            'item_id' => $secondItem->id,
            'quantity' => 3,
        ]);
        TransactionDetail::create([
            'transaction_id' => $overdueLoan->id,
            'item_id' => $firstItem->id,
            'quantity' => 4,
        ]);
        TransactionDetail::create([
            'transaction_id' => $returnedLateLoan->id,
            'item_id' => $secondItem->id,
            'quantity' => 6,
        ]);

        Notification::create([
            'user_id' => $member->id,
            'title' => 'Belum dibaca',
            'message' => 'Notifikasi baru.',
            'type' => 'info',
        ]);
        Notification::create([
            'user_id' => $member->id,
            'title' => 'Sudah dibaca',
            'message' => 'Notifikasi lama.',
            'type' => 'info',
            'is_read' => true,
        ]);

        $this->actingAs($member)
            ->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.active_loans', 3)
            ->assertJsonPath('data.pending_loans', 1)
            ->assertJsonPath('data.nearest_due.transaction_id', $overdueLoan->id)
            ->assertJsonPath('data.nearest_due.due_date', '2026-11-30')
            ->assertJsonPath('data.unread_notifications', 1);

        $this->actingAs($admin)
            ->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.total_books', 2)
            ->assertJsonPath('data.total_categories', 1)
            ->assertJsonPath('data.pending_requests', 1)
            ->assertJsonPath('data.borrowed_books', 9)
            ->assertJsonPath('data.late_transactions', 1);
    }

    private function createItem(Category $category, string $title, string $isbn): Item
    {
        return Item::create([
            'category_id' => $category->id,
            'title' => $title,
            'author' => 'Penulis',
            'publisher' => 'Penerbit',
            'publish_year' => 2024,
            'isbn' => $isbn,
            'stock' => 5,
        ]);
    }

    private function createTransaction(
        User $member,
        string $status,
        string $dueDate,
        ?string $returnDate = null,
    ): Transaction {
        return Transaction::create([
            'user_id' => $member->id,
            'loan_date' => '2026-12-01',
            'due_date' => $dueDate,
            'return_date' => $returnDate,
            'status' => $status,
            'fine_amount' => 0,
        ]);
    }
}
