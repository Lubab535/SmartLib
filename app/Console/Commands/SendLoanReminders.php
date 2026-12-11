<?php

namespace App\Console\Commands;

use App\Models\Notification;
use App\Models\Transaction;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

#[Signature('loans:send-reminders')]
#[Description('Kirim pengingat jatuh tempo peminjaman buku.')]
class SendLoanReminders extends Command
{
    public function handle(): int
    {
        $today = today();
        $tomorrow = $today->copy()->addDay();
        $sentCount = 0;

        Transaction::query()
            ->where('status', 'borrowed')
            ->where(function (Builder $query) use ($today, $tomorrow): void {
                $query->whereDate('due_date', $tomorrow->toDateString())
                    ->orWhereDate('due_date', '<', $today->toDateString());
            })
            ->orderBy('id')
            ->chunkById(100, function (Collection $transactions) use (
                $today,
                $tomorrow,
                &$sentCount,
            ): void {
                foreach ($transactions as $transaction) {
                    $sent = DB::transaction(function () use (
                        $transaction,
                        $today,
                        $tomorrow,
                    ): bool {
                        $lockedTransaction = Transaction::query()
                            ->whereKey($transaction->getKey())
                            ->lockForUpdate()
                            ->first();

                        if ($lockedTransaction === null || $lockedTransaction->status !== 'borrowed') {
                            return false;
                        }

                        $isOverdue = $lockedTransaction->due_date->lt($today);
                        $isDueTomorrow = $lockedTransaction->due_date->toDateString()
                            === $tomorrow->toDateString();

                        if (! $isOverdue && ! $isDueTomorrow) {
                            return false;
                        }

                        if ($isOverdue) {
                            $lockedTransaction->update(['status' => 'late']);
                        }

                        $title = $isOverdue
                            ? 'Peminjaman terlambat'
                            : 'Pengingat pengembalian';

                        if (
                            $lockedTransaction->notifications()
                                ->where('type', 'reminder')
                                ->where('title', $title)
                                ->exists()
                        ) {
                            return false;
                        }

                        Notification::create([
                            'user_id' => $lockedTransaction->user_id,
                            'transaction_id' => $lockedTransaction->id,
                            'title' => $title,
                            'message' => $isOverdue
                                ? 'Buku telah melewati tanggal jatuh tempo. Harap segera mengembalikan buku.'
                                : 'Buku yang dipinjam jatuh tempo besok. Harap dikembalikan tepat waktu.',
                            'type' => 'reminder',
                        ]);

                        return true;
                    });

                    $sentCount += (int) $sent;
                }
            });

        $this->info("Notifikasi pengingat terkirim: {$sentCount}");

        return self::SUCCESS;
    }
}
