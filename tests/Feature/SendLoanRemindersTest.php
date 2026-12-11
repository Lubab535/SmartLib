<?php

namespace Tests\Feature;

use App\Models\Transaction;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SendLoanRemindersTest extends TestCase
{
    use RefreshDatabase;

    public function test_reminder_command_sends_h1_and_overdue_notifications_once(): void
    {
        $this->travelTo('2026-12-01 08:00:00');
        $member = User::factory()->create(['role' => 'user']);
        $dueTomorrow = $this->createBorrowedTransaction($member, '2026-12-02');
        $alreadyOverdue = $this->createBorrowedTransaction($member, '2026-11-30');
        $pending = Transaction::create([
            'user_id' => $member->id,
            'loan_date' => '2026-12-01',
            'due_date' => '2026-12-02',
            'status' => 'pending',
            'fine_amount' => 0,
        ]);

        $this->artisan('loans:send-reminders')->assertSuccessful();
        $this->artisan('loans:send-reminders')->assertSuccessful();

        $this->assertDatabaseCount('notifications', 2);
        $this->assertDatabaseHas('notifications', [
            'transaction_id' => $dueTomorrow->id,
            'title' => 'Pengingat pengembalian',
            'type' => 'reminder',
        ]);
        $this->assertDatabaseHas('notifications', [
            'transaction_id' => $alreadyOverdue->id,
            'title' => 'Peminjaman terlambat',
            'type' => 'reminder',
        ]);
        $this->assertDatabaseHas('transactions', [
            'id' => $alreadyOverdue->id,
            'status' => 'late',
        ]);
        $this->assertDatabaseMissing('notifications', [
            'transaction_id' => $pending->id,
        ]);

        $this->travelTo('2026-12-03 08:00:00');
        $this->artisan('loans:send-reminders')->assertSuccessful();
        $this->artisan('loans:send-reminders')->assertSuccessful();

        $this->assertDatabaseCount('notifications', 3);
        $this->assertDatabaseHas('notifications', [
            'transaction_id' => $dueTomorrow->id,
            'title' => 'Peminjaman terlambat',
            'type' => 'reminder',
        ]);
        $this->assertDatabaseHas('transactions', [
            'id' => $dueTomorrow->id,
            'status' => 'late',
        ]);
    }

    private function createBorrowedTransaction(User $member, string $dueDate): Transaction
    {
        return Transaction::create([
            'user_id' => $member->id,
            'loan_date' => '2026-11-20',
            'due_date' => $dueDate,
            'status' => 'borrowed',
            'fine_amount' => 0,
        ]);
    }
}
