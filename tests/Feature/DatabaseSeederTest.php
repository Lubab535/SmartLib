<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class DatabaseSeederTest extends TestCase
{
    use RefreshDatabase;

    public function test_database_seeder_creates_expected_libsmart_demo_data(): void
    {
        $this->seed();
        $this->seed();

        $this->assertDatabaseCount('users', 3);
        $this->assertDatabaseCount('categories', 5);
        $this->assertDatabaseCount('items', 15);
        $this->assertDatabaseHas('users', [
            'email' => 'admin@libsmart.test',
            'role' => 'admin',
        ]);
        $this->assertTrue(Hash::check(
            'password',
            DB::table('users')->where('email', 'admin@libsmart.test')->value('password'),
        ));
        $this->assertGreaterThan(
            1,
            DB::table('items')->distinct()->count('stock'),
        );
    }
}
